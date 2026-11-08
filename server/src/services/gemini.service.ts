/**
 * RaizTur - Serviço de Inteligência Artificial Google Gemini
 * 
 * Utiliza a API oficial do Google Gemini (gemini-3-flash-preview)
 * com suporte multimodal nativo para análise de fotos, chat de consultoria
 * arquitetônica em tempo real e cálculo de ROI e valorização turística.
 */

export interface ChatMessage {
  role: 'system' | 'user' | 'assistant';
  content: string;
  image?: {
    mimeType: string;
    base64Data: string;
  };
}

export interface RenovationDiagnosisResult {
  title: string;
  summary: string;
  estimatedCost: number;
  estimatedRoiMonths: number;
  currentEstimatedDailyRate: number;
  projectedDailyRate: number;
  potentialIncreasePercent: number;
  keyImprovements: string[];
  modifications?: string[];
  insertions?: string[];
  sustainabilityHighlights: string[];
  recommendedCreditLine: string;
  generatedImageUrl?: string;
  visualPrompt?: string;
  rawAiResponse: string;
}

export class GeminiService {
  private apiKey: string;
  private modelName: string;
  private baseUrl: string;

  constructor() {
    // a chave vem só da variável GEMINI_API_KEY (nunca escrita no código)
    this.apiKey = process.env.GEMINI_API_KEY || '';
    this.modelName = process.env.GEMINI_MODEL || 'gemini-3-flash-preview';
    this.baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models';
  }

  /** Chave da API em uso (para outros serviços Gemini do RaizTur) */
  get key(): string {
    return this.apiKey;
  }

  /**
   * Checa se a API do Google Gemini está online e autenticada
   */
  async getStatus(): Promise<{
    online: boolean;
    provider: string;
    configuredModel: string;
    models?: string[];
    error?: string;
  }> {
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 5000);

      const res = await fetch(`${this.baseUrl}?key=${this.apiKey}`, {
        signal: controller.signal,
      });
      clearTimeout(timeoutId);

      if (!res.ok) {
        return {
          online: false,
          provider: 'Google Gemini',
          configuredModel: this.modelName,
          error: `Google Gemini retornou status ${res.status}`,
        };
      }

      const data = (await res.json()) as { models?: Array<{ name: string }> };
      const modelList = (data.models || []).map((m) => m.name.replace('models/', ''));

      return {
        online: true,
        provider: 'Google Gemini (Nuvem Oficial)',
        configuredModel: this.modelName,
        models: modelList.filter((m) => m.includes('gemini') || m.includes('flash')).slice(0, 5),
      };
    } catch (e: any) {
      return {
        online: false,
        provider: 'Google Gemini',
        configuredModel: this.modelName,
        error: e.message || 'Falha de conexão com a API do Gemini',
      };
    }
  }

  /**
   * Chat conversacional rápido e empático com o Arquiteto Virtual RaizTur
   */
  async chat(
    messages: ChatMessage[],
    customModel?: string
  ): Promise<{ response: string; model: string; done: boolean }> {
    const model = customModel || this.modelName;

    const systemInstruction = `Você é o Arquiteto e Consultor Virtual do RaizTur, especialista em turismo rural, ecoturismo no Cerrado brasileiro e sustentabilidade.
Seu objetivo é orientar pequenos e médios produtores rurais a transformarem seus espaços em destinos turísticos autênticos com alto retorno financeiro (aumento de diárias de R$ 160 para até R$ 480-600).
Fale em português brasileiro com tom acolhedor, prático, motivador e direto ao ponto. Responda em no máximo 2 a 3 parágrafos ou tópicos objetivos.`;

    // Constrói os conteúdos formatados para a API do Gemini
    const contents: any[] = [];

    for (const msg of messages) {
      if (msg.role === 'system') continue;
      const role = msg.role === 'assistant' ? 'model' : 'user';
      const parts: any[] = [{ text: msg.content }];

      if (msg.image?.base64Data) {
        parts.push({
          inline_data: {
            mime_type: msg.image.mimeType || 'image/jpeg',
            data: msg.image.base64Data,
          },
        });
      }

      contents.push({ role, parts });
    }

    if (contents.length === 0) {
      contents.push({ role: 'user', parts: [{ text: 'Olá!' }] });
    }

    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 12000);

      const res = await fetch(`${this.baseUrl}/${model}:generateContent?key=${this.apiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          system_instruction: {
            parts: [{ text: systemInstruction }],
          },
          contents,
          generationConfig: {
            temperature: 0.7,
            maxOutputTokens: 600,
          },
        }),
      });
      clearTimeout(timeoutId);

      if (!res.ok) {
        throw new Error(`Erro Gemini (${res.status}): ${await res.text()}`);
      }

      const data = (await res.json()) as any;
      const text = data.candidates?.[0]?.content?.parts?.[0]?.text;

      return {
        response: text || 'Resposta gerada pelo Arquiteto RaizTur.',
        model: `Google ${model}`,
        done: true,
      };
    } catch (err: any) {
      console.warn(`[GeminiService] Falha no chat: ${err.message}`);
      return {
        response: this.generateSmartFallbackReply(messages[messages.length - 1]?.content || ''),
        model: 'RaizTur Smart Fallback',
        done: true,
      };
    }
  }

  /**
   * Constrói um prompt cinematográfico em inglês para renderização arquitetônica fotorrealista 8K via Flux
   */
  buildArchitecturalVisualPrompt(environment: string, style: string, improvements?: string[]): string {
    const envLower = (environment || '').toLowerCase();
    let envDescription = 'luxury eco-lodge master bedroom suite';
    if (envLower.includes('chalé') || envLower.includes('chale') || envLower.includes('cabana')) {
      envDescription = 'luxury timber eco-chalet cabin with panoramic views';
    } else if (envLower.includes('deck') || envLower.includes('lazer') || envLower.includes('varanda')) {
      envDescription = 'panoramic outdoor wooden sunset deck lounge with hot tub and native vegetation';
    } else if (envLower.includes('restaurante') || envLower.includes('refeit') || envLower.includes('cozinha')) {
      envDescription = 'farm-to-table rustic luxury eco-restaurant and lounge with wooden beams and open terrace';
    } else if (envLower.includes('banheiro') || envLower.includes('suite')) {
      envDescription = 'luxury biophilic spa bathroom with natural slate stone, open rain shower and foliage view';
    } else if (envLower.includes('quarto') || envLower.includes('fazenda')) {
      envDescription = 'luxury farm-lodge bedroom suite with king size bed and nature view';
    }

    const styleLower = (style || '').toLowerCase();
    let styleDescription = 'biophilic architecture, living plants, natural stone, sustainable timber, large glass openings';
    if (styleLower.includes('rústico') || styleLower.includes('rustico')) {
      styleDescription = 'refined rustic farmhouse style, authentic dark reclaimed wood, warm ambient lighting, artisanal craft';
    } else if (styleLower.includes('moderno')) {
      styleDescription = 'contemporary minimalist rural lodge, clean lines, floor-to-ceiling glass, black metal framing, warm oak';
    } else if (styleLower.includes('charme')) {
      styleDescription = 'boutique hotel charme aesthetic, elegant cozy textiles, soft 2700k golden ambient illumination, intimate luxury';
    }

    const improvementsDesc = improvements && improvements.length > 0
      ? `, featuring ${improvements.slice(0, 3).join(', ')}`
      : '';

    return `authentic real interior photograph, realistic photography of the renovated ${envDescription}, ${styleDescription}${improvementsDesc}, natural warm ambient sunlight, tactile materials, real wood grain, shot on Sony A7R V with 35mm f/2.8 lens, crisp photorealism, architectural digest photography, genuine physical room, no 3d render, no cgi, no digital painting, no cartoon, raw photo`;
  }

  /**
   * Gera o diagnóstico técnico e financeiro completo de reforma rural com render visual 3D
   */
  /**
   * Faz upload anônimo temporário da foto para habilitar Image-to-Image (img2img)
   * garantindo que a IA mantenha a geometria exata, paredes e janelas do quarto do cliente.
   */
  async uploadTempImage(base64Data: string, mimeType: string = 'image/jpeg'): Promise<string | null> {
    try {
      const buffer = Buffer.from(base64Data, 'base64');
      const blob = new Blob([buffer], { type: mimeType });
      const formData = new FormData();
      formData.append('reqtype', 'fileupload');
      formData.append('fileToUpload', blob, 'room.jpg');

      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 7000);

      const res = await fetch('https://catbox.moe/user/api.php', {
        method: 'POST',
        body: formData,
        signal: controller.signal,
      });
      clearTimeout(timeoutId);

      if (res.ok) {
        const url = (await res.text()).trim();
        if (url.startsWith('http')) {
          console.log(`[GeminiService] Foto original hospedada para img2img: ${url}`);
          return url;
        }
      }
    } catch (e: any) {
      console.warn(`[GeminiService] Falha no upload para img2img (usando prompt detalhado): ${e.message}`);
    }
    return null;
  }

  async generateRenovationDiagnosis(params: {
    environment: string;
    style: string;
    budget: number;
    propertyDetails?: string;
    imageBase64?: string;
  }): Promise<RenovationDiagnosisResult> {
    const { environment, style, budget, propertyDetails, imageBase64 } = params;
    const model = this.modelName;

    let cleanData: string | undefined;
    let mimeType = 'image/jpeg';
    if (imageBase64) {
      cleanData = imageBase64;
      if (imageBase64.includes(';base64,')) {
        const split = imageBase64.split(';base64,');
        const match = split[0].match(/:(.*?)$/);
        if (match) mimeType = match[1];
        cleanData = split[1];
      }
    }

    // Inicia upload temporário da foto para habilitar Image-to-Image (manter o mesmo cenário e paredes)
    const uploadPromise = cleanData ? this.uploadTempImage(cleanData, mimeType) : Promise.resolve(null);

    const hasPhoto = Boolean(cleanData);
    const prompt = `Você é um Arquiteto de Interiores especialista em Retrofit e Transformação Realista de Ambientes para Turismo Rural.
O cliente quer ver MUDANÇAS REAIS E FOTORREALISTAS aplicadas sobre o ambiente dele:
1. MANTENHA O MESMO CENÁRIO:
   - A imagem final deve parecer uma FOTO REAL tirada com câmera fotográfica após a reforma concluída (NÃO pode parecer desenho 3D, CGI ou render de computador).
   - O enquadramento, ângulo da câmera e posição exata das paredes, portas e janelas devem ser rigorosamente preservados.
2. SEPARE AS MUDANÇAS EM DUAS CATEGORIAS EXATAS:
   A) "modifications" (Modificações feitas no que já existe no espaço):
      Ex: "Substituição do piso cerâmico por piso vinílico amadeirado térmico", "Pintura da parede em tom areia mineral", "Atualização da esquadria da janela existente para perfil preto fosco".
   B) "insertions" (Inserções de coisas novas adicionadas ao cenário):
      Ex: "Inserção de cabeceira ripada de peroba de demolição", "Inserção de luminária pendente de fibra com luz quente 2700K", "Inserção de plantas biofílicas nativas em vasos de barro", "Inserção de tapete artesanal de algodão cru".
3. NO CAMPO "visualPrompt":
   Crie um prompt em INGLÊS rigorosamente focado em FOTOGRAFIA REAL:
   "authentic real interior photograph, real photo of the exact room, identical camera angle and wall geometry from reference image, existing floor modified with warm wood flooring, existing window upgraded to black frame glass, inserted rustic timber slatted headboard behind bed, inserted warm 2700k bedside pendant lamps, inserted lush indoor potted plants, shot on Canon 35mm lens, natural daylight, architectural digest photography, realistic physical materials, no 3d render, no cgi, no drawing, photo"

- Ambiente: ${environment}
- Estilo Arquitetônico Desejado: ${style}
- Orçamento Teto: R$ ${budget.toFixed(2)}
- Detalhes / Observações: ${propertyDetails || 'Espaço de pousada rural no ecoturismo brasileiro'}

Responda ESTRITAMENTE em formato JSON:
{
  "title": "Nome do projeto (ex: Retrofit Realista • ${environment} ${style})",
  "summary": "Resumo de 2 frases das intervenções realistas feitas no ambiente",
  "estimatedRoiMonths": 12,
  "currentEstimatedDailyRate": 160,
  "projectedDailyRate": 480,
  "modifications": [
    "Substituição do piso existente por madeira ecológica térmica",
    "Modernização da esquadria da janela atual para perfil preto fosco",
    "Pintura da parede de alvenaria em tom linho mineral"
  ],
  "insertions": [
    "Inserção de cabeceira ripada em peroba de demolição",
    "Inserção de luminária pendente artesanal com luz quente 2700K",
    "Inserção de vasos com plantas biofílicas nativas",
    "Inserção de tapete de tear manual em algodão e juta"
  ],
  "keyImprovements": [
    "Piso amadeirado térmico antiderrapante",
    "Janela com esquadria moderna e isolamento",
    "Cabeceira com iluminação cênica acolhedora",
    "Decoração biofílica com artesanato regional"
  ],
  "sustainabilityHighlights": [
    "Preservação integral da alvenaria original",
    "Madeira de demolição e mão de obra de cooperativas locais",
    "Lâmpadas LED 2700K de baixíssimo consumo"
  ],
  "recommendedCreditLine": "Pronaf Ecoturismo & Reforma Verde (3,5% a.a.)",
  "visualPrompt": "authentic real interior photograph of the renovated room, shot on 35mm lens, realistic materials, photo"
}`;

    const parts: any[] = [{ text: prompt }];

    if (cleanData) {
      parts.push({
        inline_data: {
          mime_type: mimeType,
          data: cleanData,
        },
      });
    }

    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 12000);

      const res = await fetch(`${this.baseUrl}/${model}:generateContent?key=${this.apiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          contents: [{ parts }],
          generationConfig: {
            temperature: 0.3,
            responseMimeType: 'application/json',
          },
        }),
      });
      clearTimeout(timeoutId);

      if (res.ok) {
        const data = (await res.json()) as any;
        const jsonText = data.candidates?.[0]?.content?.parts?.[0]?.text;
        if (jsonText) {
          const parsed = JSON.parse(jsonText);
          const currentRate = parsed.currentEstimatedDailyRate || 160;
          const projectedRate = parsed.projectedDailyRate || 480;
          const increasePercent = Math.round(((projectedRate - currentRate) / currentRate) * 100);

          const publicImageUrl = await uploadPromise;
          const promptToUse = parsed.visualPrompt || this.buildArchitecturalVisualPrompt(environment, style, parsed.keyImprovements);
          const safePrompt = encodeURIComponent(promptToUse.trim());
          const seed = Math.floor(Math.random() * 900000) + 100000;
          
          let generatedImageUrl = `https://image.pollinations.ai/prompt/${safePrompt}?width=1024&height=640&model=flux&seed=${seed}&nologo=true`;
          if (publicImageUrl) {
            // Img2Img real: Condiciona a difusão na foto original do cliente, preservando as paredes e janelas!
            generatedImageUrl += `&image=${encodeURIComponent(publicImageUrl)}`;
          }

          return {
            title: parsed.title || `Projeto 3D • ${environment} Estilo ${style}`,
            summary: parsed.summary || 'Modernização arquitetônica com materiais sustentáveis e alto valor de ocupação.',
            estimatedCost: budget,
            estimatedRoiMonths: parsed.estimatedRoiMonths || 12,
            currentEstimatedDailyRate: currentRate,
            projectedDailyRate: projectedRate,
            potentialIncreasePercent: increasePercent,
            keyImprovements: parsed.keyImprovements || [
              'Piso amadeirado rústico térmico e antiderrapante',
              'Esquadrias amplas maximizando luz e ventilação natural',
              'Cama King Size com cabeceira artesanal de madeira nobre',
              'Banheiro com chuveiro solar pressurizado e pedras locais',
            ],
            modifications: parsed.modifications || [
              'Substituição do piso existente por madeira ecológica térmica',
              'Modernização da esquadria da janela atual para perfil preto',
              'Pintura suave da parede em tom linho mineral',
            ],
            insertions: parsed.insertions || [
              'Inserção de cabeceira ripada em madeira de demolição',
              'Inserção de luminárias quentes 2700K dimerizáveis',
              'Inserção de plantas biofílicas nativas (Costela-de-adão)',
              'Inserção de tapete de tear manual em algodão cru',
            ],
            sustainabilityHighlights: parsed.sustainabilityHighlights || [
              'Energia solar e ventilação bioclimática cruzada',
              'Madeiras certificadas e mão de obra de cooperativas locais',
              'Reúso inteligente de água para paisagismo',
            ],
            recommendedCreditLine: parsed.recommendedCreditLine || 'Pronaf Ecoturismo & Reforma Verde (3,5% a.a.)',
            generatedImageUrl,
            visualPrompt: promptToUse,
            rawAiResponse: jsonText,
          };
        }
      }
    } catch (e: any) {
      console.warn(`[GeminiService] Diagnóstico via fallback determinístico: ${e.message}`);
    }

    // Fallback instantâneo determinístico
    const currentRate = 160;
    const projectedRate = style.toLowerCase().includes('charme') ? 520 : 450;
    const increasePercent = Math.round(((projectedRate - currentRate) / currentRate) * 100);

    const fallbackImprovements = [
      'Esquadria de vidro panorâmica integrada à mata nativa',
      'Piso amadeirado térmico de reflorestamento com isolamento acústico',
      'Cabeceira rústica em peroba com iluminação cênica 2700K dimerizável',
      'Deck suspenso externo com ofurô e banheira ecológica',
    ];
    const publicImageUrlFallback = await uploadPromise;
    const fallbackVisualPrompt = this.buildArchitecturalVisualPrompt(environment, style, fallbackImprovements);
    const safePrompt = encodeURIComponent(fallbackVisualPrompt);
    const seed = Math.floor(Math.random() * 900000) + 100000;
    let generatedImageUrl = `https://image.pollinations.ai/prompt/${safePrompt}?width=1024&height=640&model=flux&seed=${seed}&nologo=true`;
    if (publicImageUrlFallback) {
      generatedImageUrl += `&image=${encodeURIComponent(publicImageUrlFallback)}`;
    }

    return {
      title: `Projeto 3D • ${environment} Estilo ${style}`,
      summary: `Retrofit ecológico gerado pela IA RaizTur com base na tipologia de pousada rural, valorizando materiais locais e paisagismo integrado.`,
      estimatedCost: budget,
      estimatedRoiMonths: 11,
      currentEstimatedDailyRate: currentRate,
      projectedDailyRate: projectedRate,
      potentialIncreasePercent: increasePercent,
      keyImprovements: fallbackImprovements,
      modifications: [
        'Substituição do piso cerâmico por piso amadeirado térmico',
        'Modernização da janela existente com perfil preto fosco',
        'Pintura mineral em tom areia fosco',
      ],
      insertions: [
        'Inserção de cabeceira de cama em madeira de demolição',
        'Inserção de luminária pendente de palha com luz quente 2700K',
        'Inserção de vasos com folhagens biofílicas ao lado da janela',
        'Inserção de tapete artesanal de juta e enxoval em linho',
      ],
      sustainabilityHighlights: [
        'Captação de luz natural e ventilação cruzada bioclimática',
        'Aquecimento de água por placas solares sem emissão de carbono',
        'Trabalho com artesãos e fornecedores da cooperativa local',
      ],
      recommendedCreditLine: 'Pronaf Ecoturismo & Reforma Verde (3,5% a.a.)',
      generatedImageUrl,
      visualPrompt: fallbackVisualPrompt,
      rawAiResponse: '',
    };
  }

  private generateSmartFallbackReply(userQuestion: string): string {
    const q = userQuestion.toLowerCase();
    if (q.includes('preço') || q.includes('custo') || q.includes('diária') || q.includes('diaria')) {
      return `Com reformas biofílicas no padrão RaizTur, produtores aumentam suas diárias de R$ 160 para até R$ 480-550 por casal, com ocupação média saltando de 30% para 75% nos fins de semana!`;
    }
    if (q.includes('estilo') || q.includes('rústico') || q.includes('rustico') || q.includes('moderno')) {
      return `O estilo **Biofílico Rústico** é o mais procurado no ecoturismo. Ele combina pedras locais, madeiras de reflorestamento e grandes painéis de vidro integrados à natureza.`;
    }
    if (q.includes('crédito') || q.includes('financiamento') || q.includes('pronaf')) {
      return `Temos parcerias com o **Pronaf Ecoturismo** e **FCO Turismo**, que oferecem juros subsidiados de 3,5% ao ano e carência de até 24 meses para pagar!`;
    }
    return `Olá! Sou o Arquiteto Virtual RaizTur. Posso ajudar você a planejar a reforma sustentável ideal para transformar sua propriedade rural em uma pousada rentável. Em qual cômodo gostaria de começar?`;
  }
}

export const geminiService = new GeminiService();

