import express, { Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import bcrypt from 'bcryptjs';
import { PrismaClient } from '@prisma/client';
import { authMiddleware, AuthRequest, generateToken } from './middleware/auth';
import { geminiService } from './services/gemini.service';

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

app.listen(port, () => {
  console.log(`🚀 RaizTur API rodando na porta ${port}`);
});
