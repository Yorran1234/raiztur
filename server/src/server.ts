// Primeiro: carrega e limpa as variáveis (=, espaços, aspas) antes dos serviços
import './env';
import express, { Request, Response } from 'express';
import cors from 'cors';
import bcrypt from 'bcryptjs';
import { PrismaClient, Prisma } from '@prisma/client';
import jwt from 'jsonwebtoken';
import { authMiddleware, AuthRequest, generateToken } from './middleware/auth';
import { geminiService } from './services/gemini.service';
import { formatterService, MediaRef } from './services/formatter.service';
import { storage } from './services/storage.service';


const app = express();
const prisma = new PrismaClient();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ limit: '50mb', extended: true }));

// -------------------------------------------------------------
// Healthcheck
// -------------------------------------------------------------
app.get('/health', (_req: Request, res: Response) => {
  res.json({ status: 'ok', service: 'RaizTur API', timestamp: new Date() });
});

// -------------------------------------------------------------
// AUTENTICAÇÃO (RF01 & RF02)
// -------------------------------------------------------------

// 1. Registro de Produtor
app.post('/api/auth/register', async (req: Request, res: Response) => {
  try {
    const { name, email, password, phone, cpfCnpj, propertyName, city, state } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({ error: 'Nome, e-mail e senha são obrigatórios.' });
    }

    const existingUser = await prisma.user.findUnique({ where: { email } });
    if (existingUser) {
      return res.status(409).json({ error: 'Este e-mail já está cadastrado.' });
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const user = await prisma.user.create({
      data: {
        name,
        email,
        passwordHash,
        phone,
        cpfCnpj,
        role: 'PRODUCER',
        properties: propertyName ? {
          create: {
            name: propertyName,
            city: city || 'Rio Verde',
            state: state || 'GO',
            circuitName: 'Circuito Águas do Cerrado & Ecoturismo',
          }
        } : undefined,
      },
      include: {
        properties: true,
      },
    });

    const token = generateToken(user.id, user.role);

    return res.status(201).json({
      message: 'Produtor cadastrado com sucesso!',
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        properties: user.properties,
      },
    });
  } catch (error) {
    console.error('Erro no registro:', error);
    return res.status(500).json({ error: 'Erro ao criar conta de produtor.' });
  }
});

// 2. Login com E-mail ou Telefone + Senha
app.post('/api/auth/login', async (req: Request, res: Response) => {
  try {
    const { emailOrPhone, password } = req.body;

    if (!emailOrPhone || !password) {
      return res.status(400).json({ error: 'Credenciais incompletas.' });
    }

    // Busca por e-mail ou telefone
    const user = await prisma.user.findFirst({
      where: {
        OR: [
          { email: emailOrPhone },
          { phone: emailOrPhone },
        ],
      },
      include: {
        properties: true,
      },
    });

    if (!user || !user.passwordHash) {
      return res.status(401).json({ error: 'Usuário ou senha incorretos.' });
    }

    const isValidPassword = await bcrypt.compare(password, user.passwordHash);
    if (!isValidPassword) {
      return res.status(401).json({ error: 'Usuário ou senha incorretos.' });
    }

    const token = generateToken(user.id, user.role);

    return res.json({
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        cpfCnpj: user.cpfCnpj,
        role: user.role,
        properties: user.properties,
      },
    });
  } catch (error) {
    console.error('Erro no login:', error);
    return res.status(500).json({ error: 'Erro ao autenticar usuário.' });
  }
});

// 3. Obter Perfil do Usuário Logado
app.get('/api/auth/me', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.userId },
      include: {
        properties: true,
        simulations: {
          include: { creditOffer: true },
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!user) {
      return res.status(404).json({ error: 'Usuário não encontrado.' });
    }

    return res.json({
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      cpfCnpj: user.cpfCnpj,
      role: user.role,
      properties: user.properties,
      simulations: user.simulations,
    });
  } catch (error) {
    return res.status(500).json({ error: 'Erro ao buscar dados do perfil.' });
  }
});

// -------------------------------------------------------------
// OFERTAS DE CRÉDITO
// -------------------------------------------------------------
app.get('/api/credit-offers', async (_req: Request, res: Response) => {
  try {
    const offers = await prisma.creditOffer.findMany({
      where: { isActive: true },
      orderBy: { maxAmountNumeric: 'desc' },
    });
    res.json(offers);
  } catch (error) {
    console.error('Erro ao buscar ofertas de crédito:', error);
    res.status(500).json({ error: 'Erro ao buscar ofertas de crédito' });
  }
});

app.get('/api/credit-offers/:id', async (req: Request, res: Response) => {
  try {
    const offer = await prisma.creditOffer.findUnique({
      where: { id: req.params.id },
    });
    if (!offer) {
      return res.status(404).json({ error: 'Oferta não encontrada' });
    }
    res.json(offer);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao buscar detalhes da oferta' });
  }
});

// -------------------------------------------------------------
// SIMULAÇÕES & PROPOSTAS DE CRÉDITO (RF33 a RF36)
// -------------------------------------------------------------
app.post('/api/simulations', async (req: Request, res: Response) => {
  try {
    const { creditOfferId, requestedAmount, termMonths, estimatedInstallment, destinationNotes } = req.body;
    // dono vem do token (nunca do corpo): ninguém registra pedido em nome de outro
    const userId = optionalUserId(req);
    
    const simulation = await prisma.creditSimulation.create({
      data: {
        creditOfferId,
        requestedAmount: Number(requestedAmount),
        termMonths: Number(termMonths),
        estimatedInstallment: Number(estimatedInstallment),
        destinationNotes,
        userId: userId || null,
        status: 'EM_ANALISE',
      },
      include: {
        creditOffer: true,
      },
    });

    res.status(201).json(simulation);
  } catch (error) {
    console.error('Erro ao registrar simulação:', error);
    res.status(500).json({ error: 'Erro ao salvar simulação de crédito' });
  }
});

// Listar propostas do usuário logado (só as dele)
app.get('/api/simulations/me', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const list = await prisma.creditSimulation.findMany({
      where: { userId: req.userId },
      include: { creditOffer: true },
      orderBy: { createdAt: 'desc' },
    });
    res.json(list);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar propostas.' });
  }
});

// Rota antiga: só aceita o próprio id
app.get('/api/simulations/user/:userId', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    if (req.params.userId !== req.userId) return res.status(403).json({ error: 'Você só pode ver os seus pedidos.' });
    const list = await prisma.creditSimulation.findMany({
      where: { userId: req.params.userId },
      include: { creditOffer: true },
      orderBy: { createdAt: 'desc' },
    });
    res.json(list);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao listar propostas.' });
  }
});

// -------------------------------------------------------------
// EDUTUR / TUTORIAIS
// -------------------------------------------------------------
app.get('/api/tutorials', async (_req: Request, res: Response) => {
  try {
    const tutorials = await prisma.tutorialVideo.findMany({
      orderBy: { createdAt: 'desc' },
    });
    res.json(tutorials);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao buscar tutoriais' });
  }
});

// -------------------------------------------------------------
// PROPRIEDADES / POUSADA (RF03, RF04)
// -------------------------------------------------------------
// Propriedade do usuário logado (sem dados de outros produtores)
app.get('/api/properties/default', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const property = await prisma.property.findFirst({
      where: { userId: req.userId },
      include: {
        user: { select: { id: true, name: true, email: true, phone: true } },
        renovations: {
          include: { items: true },
        },
      },
    });
    res.json(property);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao buscar dados da pousada' });
  }
});

// Criar ou atualizar propriedade
app.post('/api/properties', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const { name, city, state, areaHectares, currentRooms, currentDailyRate, projectedRate } = req.body;

    const property = await prisma.property.create({
      data: {
        userId: req.userId!,
        name,
        city: city || 'Rio Verde',
        state: state || 'GO',
        totalRooms: Number(currentRooms) || 1,
        currentDailyRate: Number(currentDailyRate) || 0,
        projectedRate: Number(projectedRate) || 0,
      },
    });

    res.status(201).json(property);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao salvar propriedade.' });
  }
});

// -------------------------------------------------------------
// PLANEJADOR DE REFORMA IA
// -------------------------------------------------------------
app.post('/api/renovations/plan', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const { propertyId, title, category, estimatedCost, estimatedRoiMonths, newDailyRateGoal, aiDiagnosis, items } = req.body;
    // só na propriedade do próprio usuário
    if (propertyId) {
      const owned = await prisma.property.findFirst({ where: { id: propertyId, userId: req.userId } });
      if (!owned) return res.status(404).json({ error: 'Propriedade não encontrada.' });
    }

    const plan = await prisma.renovationPlan.create({
      data: {
        propertyId: propertyId || null,
        userId: req.userId,
        title,
        category,
        estimatedCost: Number(estimatedCost),
        estimatedRoiMonths: Number(estimatedRoiMonths),
        newDailyRateGoal: Number(newDailyRateGoal),
        aiDiagnosis,
        items: items ? {
          create: items.map((item: { actionTitle: string; estimatedValue: number }) => ({
            actionTitle: item.actionTitle,
            estimatedValue: Number(item.estimatedValue),
          })),
        } : undefined,
      },
      include: { items: true },
    });

    res.status(201).json(plan);
  } catch (error) {
    console.error('Erro ao salvar planejamento de reforma:', error);
    res.status(500).json({ error: 'Erro ao salvar planejamento' });
  }
});

// -------------------------------------------------------------
// INTEGRAÇÃO COM IA GOOGLE GEMINI (Nuvem Oficial)
// -------------------------------------------------------------

// 1. Status e Conexão com Google Gemini
app.get('/api/ai/status', async (_req: Request, res: Response) => {
  try {
    const status = await geminiService.getStatus();
    res.json(status);
  } catch (error: any) {
    res.status(500).json({ error: error.message || 'Erro ao verificar status do Gemini' });
  }
});

// 2. Chat Conversacional com Google Gemini
app.post('/api/ai/chat', async (req: Request, res: Response) => {
  try {
    const { messages, model } = req.body;
    if (!messages || !Array.isArray(messages)) {
      return res.status(400).json({ error: 'Array de mensagens é obrigatório.' });
    }

    const reply = await geminiService.chat(messages, model);
    res.json(reply);
  } catch (error: any) {
    console.error('Erro no endpoint /api/ai/chat:', error);
    res.status(500).json({ error: 'Erro ao processar mensagem com o Google Gemini' });
  }
});

// 3. Diagnóstico e Planejamento de Reforma com Google Gemini
app.post('/api/ai/diagnose', async (req: Request, res: Response) => {
  try {
    const { environment, style, budget, propertyDetails, imageBase64 } = req.body;
    if (!environment || !style || budget === undefined) {
      return res.status(400).json({ error: 'Campos environment, style e budget são obrigatórios.' });
    }

    const diagnosis = await geminiService.generateRenovationDiagnosis({
      environment,
      style,
      budget: Number(budget),
      propertyDetails,
      imageBase64,
    });

    res.json(diagnosis);
  } catch (error: any) {
    console.error('Erro no endpoint /api/ai/diagnose:', error);
    res.status(500).json({ error: 'Erro ao gerar diagnóstico de reforma com Gemini' });
  }
});

// -------------------------------------------------------------
// FORMATADOR DE PRODUTO TURÍSTICO (IA)
// -------------------------------------------------------------

const MAX_UPLOAD_MB = Number(process.env.MAX_UPLOAD_MB || 80);

function optionalUserId(req: Request): string | undefined {
  const h = req.headers.authorization;
  if (!h?.startsWith('Bearer ')) return undefined;
  try {
    return (jwt.verify(h.split(' ')[1], process.env.JWT_SECRET || 'raiztur_super_secret_jwt_key_2026') as any).userId;
  } catch {
    return undefined;
  }
}

function mediaUrl(req: Request, id: string) {
  const proto = (req.headers['x-forwarded-proto'] as string) || req.protocol;
  return `${proto}://${req.get('host')}/api/media/${id}`;
}

/** Mídias do produto: só as que pertencem ao mesmo usuário. */
async function loadMediaRefs(media: any, userId: string): Promise<MediaRef[]> {
  const list = Array.isArray(media) ? media : [];
  const assets = await prisma.mediaAsset.findMany({ where: { id: { in: list.map((m: any) => String(m.mediaId)) }, userId } });
  return list
    .map((m: any) => {
      const a = assets.find((x) => x.id === m.mediaId);
      return a && { mediaId: a.id, area: String(m.area || 'Área'), kind: a.kind === 'video' ? 'video' : 'photo', mimeType: a.mimeType, fileName: a.fileName };
    })
    .filter(Boolean) as MediaRef[];
}

/** Produto do usuário logado; null se não existe ou é de outra pessoa. */
async function ownProduct(req: AuthRequest) {
  const product = await prisma.tourismProduct.findUnique({ where: { id: req.params.id } });
  return product && product.userId === req.userId ? product : null;
}

/** Aceita as mídias só se forem do próprio usuário. */
async function ownMediaList(media: any, userId: string) {
  const list = Array.isArray(media) ? media : [];
  const ids = list.map((m: any) => String(m?.mediaId));
  const count = await prisma.mediaAsset.count({ where: { id: { in: ids }, userId } });
  return count === new Set(ids).size ? list : null;
}


/** Tipo do arquivo pelos primeiros bytes (quando o navegador não informa). */
function sniffMime(buf: Buffer): string | null {
  const hex = buf.subarray(0, 12).toString('hex');
  const ascii = buf.subarray(0, 12).toString('latin1');
  if (hex.startsWith('ffd8ff')) return 'image/jpeg';
  if (hex.startsWith('89504e47')) return 'image/png';
  if (ascii.startsWith('GIF8')) return 'image/gif';
  if (ascii.startsWith('RIFF') && ascii.slice(8, 12) === 'WEBP') return 'image/webp';
  if (ascii.slice(4, 8) === 'ftyp') {
    const brand = ascii.slice(8, 12);
    if (/heic|heix|mif1|msf1/.test(brand)) return 'image/heic';
    if (brand.startsWith('qt')) return 'video/quicktime';
    return 'video/mp4';
  }
  if (hex.startsWith('1a45dfa3')) return 'video/webm';
  return null;
}
// Upload de foto ou vídeo (corpo binário, Content-Type image/* ou video/*)
app.post(
  '/api/media',
  authMiddleware,
  // aceita qualquer Content-Type: alguns navegadores mandam a foto sem tipo
  express.raw({ type: () => true, limit: `${MAX_UPLOAD_MB}mb` }),
  async (req: AuthRequest, res: Response) => {
    try {
      if (!Buffer.isBuffer(req.body) || req.body.length === 0) {
        return res.status(400).json({ error: 'O arquivo chegou vazio. Tente enviar de novo.' });
      }
      const declared = (req.headers['content-type'] || '').split(';')[0].trim().toLowerCase();
      // tipo informado pelo app; se não vier (ou vier genérico), descobre pelos bytes
      const mimeType = /^(image|video)\//.test(declared) ? declared : sniffMime(req.body);
      if (!mimeType) {
        return res.status(400).json({ error: 'Envie uma foto (JPG, PNG, WEBP ou HEIC) ou um vídeo (MP4 ou MOV).' });
      }
      const { fileName } = await formatterService.saveFile(req.body, mimeType);
      const asset = await prisma.mediaAsset.create({
        data: { userId: req.userId, kind: mimeType.startsWith('video/') ? 'video' : 'photo', mimeType, fileName, size: req.body.length },
      });
      res.status(201).json({ id: asset.id, kind: asset.kind, mimeType, size: asset.size, url: mediaUrl(req, asset.id) });
    } catch (error: any) {
      console.error('Erro no upload de mídia:', error);
      res.status(500).json({ error: 'Não foi possível salvar o arquivo.' });
    }
  },
);

// Só o dono vê o arquivo (de outra pessoa responde 404, como se não existisse)
app.get('/api/media/:id', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const asset = await prisma.mediaAsset.findUnique({ where: { id: req.params.id } });
    if (!asset || asset.userId !== req.userId) return res.status(404).end();
    // vem do Cloudflare R2 (ou do disco, para mídias antigas)
    const file = await storage.stream(asset.fileName);
    if (!file) return res.status(404).end();
    res.setHeader('Content-Type', asset.mimeType);
    res.setHeader('Cache-Control', 'private, max-age=31536000, immutable');
    if (file.size !== undefined) res.setHeader('Content-Length', String(file.size));
    file.body.on('error', () => res.destroy());
    file.body.pipe(res);
  } catch (error: any) {
    console.error('Erro ao abrir mídia:', error?.message);
    if (!res.headersSent) res.status(404).end();
  }
});

// -------------------------------------------------------------
// PROGRESSO DO PRODUTOR (trilha, regulamentação, pedidos, quartos)
// Só o próprio usuário lê e grava o seu progresso.
// -------------------------------------------------------------
const MAX_PROGRESS_BYTES = 512 * 1024;

app.get('/api/progress', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const row = await prisma.userProgress.findUnique({ where: { userId: req.userId! } });
    res.json({ data: row?.data ?? null, updatedAt: row?.updatedAt ?? null });
  } catch (error: any) {
    console.error('Erro ao ler progresso:', error?.message);
    res.status(500).json({ error: 'Não foi possível carregar o seu progresso.' });
  }
});

app.put('/api/progress', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const data = req.body?.data;
    if (!data || typeof data !== 'object' || Array.isArray(data)) {
      return res.status(400).json({ error: 'Progresso inválido.' });
    }
    if (JSON.stringify(data).length > MAX_PROGRESS_BYTES) {
      return res.status(413).json({ error: 'Progresso grande demais.' });
    }
    const row = await prisma.userProgress.upsert({
      where: { userId: req.userId! },
      create: { userId: req.userId!, data },
      update: { data },
    });
    res.json({ ok: true, updatedAt: row.updatedAt });
  } catch (error: any) {
    console.error('Erro ao salvar progresso:', error?.message);
    res.status(500).json({ error: 'Não foi possível salvar o seu progresso.' });
  }
});

// Cria um produto em formatação com as respostas do passo "Seu negócio"
app.post('/api/products', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const media = await ownMediaList(req.body?.media ?? [], req.userId!);
    if (!media) return res.status(400).json({ error: 'Envie fotos e vídeos da sua propriedade.' });
    const product = await prisma.tourismProduct.create({
      data: { profile: req.body?.profile ?? {}, media, userId: req.userId },
    });
    res.status(201).json(product);
  } catch (error: any) {
    console.error('Erro ao criar produto:', error);
    res.status(500).json({ error: 'Não foi possível salvar o produto.' });
  }
});

app.get('/api/products/:id', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const product = await ownProduct(req);
    if (!product) return res.status(404).json({ error: 'Produto não encontrado.' });
    res.json(product);
  } catch {
    res.status(404).json({ error: 'Produto não encontrado.' });
  }
});

app.patch('/api/products/:id', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    if (!(await ownProduct(req))) return res.status(404).json({ error: 'Produto não encontrado.' });
    const { profile, title } = req.body || {};
    let media = req.body?.media;
    if (media !== undefined) {
      media = await ownMediaList(media, req.userId!);
      if (!media) return res.status(400).json({ error: 'Envie fotos e vídeos da sua propriedade.' });
    }
    const product = await prisma.tourismProduct.update({
      where: { id: req.params.id },
      data: { ...(profile !== undefined && { profile }), ...(media !== undefined && { media }), ...(title !== undefined && { title }) },
    });
    res.json(product);
  } catch {
    res.status(404).json({ error: 'Produto não encontrado.' });
  }
});

// Passos 1-3: análise das fotos e vídeos e ideias de produto
app.post('/api/products/:id/analyze', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const product = await ownProduct(req);
    if (!product) return res.status(404).json({ error: 'Produto não encontrado.' });
    const media = await loadMediaRefs(product.media, req.userId!);
    if (media.length === 0) return res.status(400).json({ error: 'Envie ao menos uma foto ou vídeo da propriedade.' });

    const analysis = await formatterService.analyzeProperty(product.profile, media);
    const updated = await prisma.tourismProduct.update({
      where: { id: product.id },
      data: { analysis, status: 'analyzed', chosenConceptId: null, visualization: Prisma.DbNull },
    });
    res.json(updated);
  } catch (error: any) {
    console.error('Erro na análise do formatador:', error);
    res.status(502).json({ error: 'A IA não conseguiu analisar agora. Tente de novo em instantes.' });
  }
});

// Diagnóstico inteligente: já tem x quer criar -> desafio
app.post('/api/diagnosis', async (req: Request, res: Response) => {
  try {
    const has = Array.isArray(req.body?.has) ? req.body.has.map(String).slice(0, 20) : [];
    const wants = Array.isArray(req.body?.wants) ? req.body.wants.map(String).slice(0, 20) : [];
    if (has.length === 0 && wants.length === 0) return res.status(400).json({ error: 'Conte o que o negócio já tem ou quer criar.' });
    const out = await formatterService.diagnose(has, wants, typeof req.body?.notes === 'string' ? req.body.notes.slice(0, 500) : undefined);
    res.json({
      challenge: String(out.challenge || ''),
      opportunities: Array.isArray(out.opportunities) ? out.opportunities.map(String).slice(0, 4) : [],
      firstSteps: Array.isArray(out.firstSteps) ? out.firstSteps.map(String).slice(0, 4) : [],
    });
  } catch (error: any) {
    console.error('Erro no diagnóstico:', error?.message);
    res.status(502).json({ error: 'A IA não respondeu agora.' });
  }
});

// Passo 4: como ficaria + infraestrutura a investir
app.post('/api/products/:id/visualize', authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const product = await ownProduct(req);
    if (!product) return res.status(404).json({ error: 'Produto não encontrado.' });
    if (!product.analysis) return res.status(400).json({ error: 'Analise a propriedade primeiro.' });
    const analysis = product.analysis as any;
    const concept = (analysis.concepts || []).find((c: any) => c.id === req.body?.conceptId);
    if (!concept) return res.status(400).json({ error: 'Escolha uma das ideias de produto.' });

    const media = await loadMediaRefs(product.media, req.userId!);
    // itens escolhidos na trilha: a IA só propõe e desenha essas melhorias
    const list = (v: any) => (Array.isArray(v) ? v.map(String).map((s: string) => s.slice(0, 80)).slice(0, 12) : []);
    const vis = await formatterService.visualize(analysis, concept, media, { has: list(req.body?.has), wants: list(req.body?.wants) });

    // Salva as imagens geradas como mídia do produto
    for (const s of vis.spaces) {
      (s as any).afterMediaId = null;
      if (s.after) {
        try {
          const { fileName } = await formatterService.saveFile(s.after.data, s.after.mimeType);
          const asset = await prisma.mediaAsset.create({
            data: { userId: req.userId, kind: 'generated', mimeType: s.after.mimeType, fileName, size: s.after.data.length },
          });
          (s as any).afterMediaId = asset.id;
        } catch (e: any) {
          // se não salvar a imagem, o plano do espaço aparece mesmo assim
          console.error(`Erro ao salvar a imagem do depois (${s.name}):`, e?.message);
        }
      }
      delete (s as any).after;
    }

    const updated = await prisma.tourismProduct.update({
      where: { id: product.id },
      data: { chosenConceptId: concept.id, title: concept.title, visualization: vis as any, status: 'visualized' },
    });
    res.json(updated);
  } catch (error: any) {
    console.error('Erro na visualização do formatador:', error);
    res.status(502).json({ error: 'A IA não conseguiu montar a visualização agora. Tente de novo.' });
  }
});

app.listen(port, () => {
  console.log(`🚀 RaizTur API rodando na porta ${port}`);
});
