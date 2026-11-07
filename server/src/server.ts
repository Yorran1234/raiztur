import express, { Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import bcrypt from 'bcryptjs';
import { PrismaClient, Prisma } from '@prisma/client';
import path from 'path';
import jwt from 'jsonwebtoken';
import { authMiddleware, AuthRequest, generateToken } from './middleware/auth';
import { geminiService } from './services/gemini.service';
import { formatterService, UPLOAD_DIR, MediaRef } from './services/formatter.service';

dotenv.config();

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
    const { creditOfferId, requestedAmount, termMonths, estimatedInstallment, destinationNotes, userId } = req.body;
    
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

// Listar propostas de um usuário
app.get('/api/simulations/user/:userId', async (req: Request, res: Response) => {
  try {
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
app.get('/api/properties/default', async (_req: Request, res: Response) => {
  try {
    const property = await prisma.property.findFirst({
      include: {
        user: true,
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
app.post('/api/renovations/plan', async (req: Request, res: Response) => {
  try {
    const { propertyId, title, category, estimatedCost, estimatedRoiMonths, newDailyRateGoal, aiDiagnosis, items } = req.body;

    const plan = await prisma.renovationPlan.create({
      data: {
        propertyId: propertyId || null,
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

async function loadMediaRefs(media: any): Promise<MediaRef[]> {
  const list = Array.isArray(media) ? media : [];
  const assets = await prisma.mediaAsset.findMany({ where: { id: { in: list.map((m: any) => m.mediaId) } } });
  return list
    .map((m: any) => {
      const a = assets.find((x) => x.id === m.mediaId);
      return a && { mediaId: a.id, area: String(m.area || 'Área'), kind: a.kind === 'video' ? 'video' : 'photo', mimeType: a.mimeType, fileName: a.fileName };
    })
    .filter(Boolean) as MediaRef[];
}

// Upload de foto ou vídeo (corpo binário, Content-Type image/* ou video/*)
app.post(
  '/api/media',
  express.raw({ type: ['image/*', 'video/*'], limit: `${MAX_UPLOAD_MB}mb` }),
  async (req: Request, res: Response) => {
    try {
      const mimeType = (req.headers['content-type'] || '').split(';')[0].trim();
      if (!Buffer.isBuffer(req.body) || req.body.length === 0 || !/^(image|video)\//.test(mimeType)) {
        return res.status(400).json({ error: 'Envie uma foto ou vídeo.' });
      }
      const { fileName } = formatterService.saveFile(req.body, mimeType);
      const asset = await prisma.mediaAsset.create({
        data: { kind: mimeType.startsWith('video/') ? 'video' : 'photo', mimeType, fileName, size: req.body.length },
      });
      res.status(201).json({ id: asset.id, kind: asset.kind, mimeType, size: asset.size, url: mediaUrl(req, asset.id) });
    } catch (error: any) {
      console.error('Erro no upload de mídia:', error);
      res.status(500).json({ error: 'Não foi possível salvar o arquivo.' });
    }
  },
);

app.get('/api/media/:id', async (req: Request, res: Response) => {
  try {
    const asset = await prisma.mediaAsset.findUnique({ where: { id: req.params.id } });
    if (!asset) return res.status(404).end();
    res.setHeader('Content-Type', asset.mimeType);
    res.setHeader('Cache-Control', 'private, max-age=31536000, immutable');
    res.sendFile(path.join(UPLOAD_DIR, path.basename(asset.fileName)), (err) => {
      if (err && !res.headersSent) res.status(404).end();
    });
  } catch {
    res.status(404).end();
  }
});

// Cria um produto em formatação com as respostas do passo "Seu negócio"
app.post('/api/products', async (req: Request, res: Response) => {
  try {
    const product = await prisma.tourismProduct.create({
      data: { profile: req.body?.profile ?? {}, media: req.body?.media ?? [], userId: optionalUserId(req) },
    });
    res.status(201).json(product);
  } catch (error: any) {
    console.error('Erro ao criar produto:', error);
    res.status(500).json({ error: 'Não foi possível salvar o produto.' });
  }
});

app.get('/api/products/:id', async (req: Request, res: Response) => {
  try {
    const product = await prisma.tourismProduct.findUnique({ where: { id: req.params.id } });
    if (!product) return res.status(404).json({ error: 'Produto não encontrado.' });
    res.json(product);
  } catch {
    res.status(404).json({ error: 'Produto não encontrado.' });
  }
});

app.patch('/api/products/:id', async (req: Request, res: Response) => {
  try {
    const { profile, media, title } = req.body || {};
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
app.post('/api/products/:id/analyze', async (req: Request, res: Response) => {
  try {
    const product = await prisma.tourismProduct.findUnique({ where: { id: req.params.id } });
    if (!product) return res.status(404).json({ error: 'Produto não encontrado.' });
    const media = await loadMediaRefs(product.media);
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
app.post('/api/products/:id/visualize', async (req: Request, res: Response) => {
  try {
    const product = await prisma.tourismProduct.findUnique({ where: { id: req.params.id } });
    if (!product?.analysis) return res.status(400).json({ error: 'Analise a propriedade primeiro.' });
    const analysis = product.analysis as any;
    const concept = (analysis.concepts || []).find((c: any) => c.id === req.body?.conceptId);
    if (!concept) return res.status(400).json({ error: 'Escolha uma das ideias de produto.' });

    const media = await loadMediaRefs(product.media);
    const vis = await formatterService.visualize(analysis, concept, media);

    // Salva as imagens geradas como mídia do produto
    for (const s of vis.spaces) {
      if (s.after) {
        const { fileName } = formatterService.saveFile(s.after.data, s.after.mimeType);
        const asset = await prisma.mediaAsset.create({
          data: { kind: 'generated', mimeType: s.after.mimeType, fileName, size: s.after.data.length },
        });
        (s as any).afterMediaId = asset.id;
      } else {
        (s as any).afterMediaId = null;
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
