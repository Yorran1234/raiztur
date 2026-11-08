/**
 * RaizTur - Formatador de Produto Turístico com IA (Google Gemini)
 *
 * Metodologias de referência:
 *  - "Desenvolvimento e Integração de Atividade Turística com foco na Produção
 *    Associada" (Goiás Turismo / MTur): produção artesanal, agropecuária,
 *    gastronomia, causos e festas como diferencial do produto; catálogo de
 *    atividades para agências e operadoras.
 *  - "Jornada de Atendimento para Estruturação de Produtos de Turismo de
 *    Experiência" (Sebrae): perfil do negócio, integração com o destino,
 *    desenho da experiência (storytelling, momentos "uau", regras),
 *    validação, acesso ao mercado e avaliação contínua.
 */
import crypto from 'crypto';
import { geminiService } from './gemini.service';
import { storage, UPLOAD_DIR } from './storage.service';
import { openaiService } from './openai.service';

export { UPLOAD_DIR };

const API_BASE = 'https://generativelanguage.googleapis.com';


/** Itens escolhidos na trilha (diagnóstico: já tem / quer criar). */
export interface TrailChoices {
  has: string[];
  wants: string[];
}

export interface MediaRef {
  mediaId: string;
  area: string;
  kind: 'photo' | 'video';
  mimeType: string;
  fileName: string;
}

export interface InfraItem {
  name: string;
  qty: number;
  unit: string;
  costMin: number;
  costMax: number;
  priority: 'essencial' | 'depois';
  why: string;
}

const METHOD_GUIDE = `Você é o Formatador de Produto Turístico do RaizTur. Ajuda pequenos produtores rurais do Cerrado (Goiás e região) a transformar o que já têm na propriedade em um produto de turismo de experiência pronto para vender.

Siga duas metodologias brasileiras:
1) Produção Associada ao Turismo (MTur / Goiás Turismo): toda produção artesanal, agroindustrial ou agropecuária com identidade local (queijo, doce, café, cachaça, farinha, artesanato, horta, ordenha), além de gastronomia, causos, festas e saberes, é um diferencial que agrega valor ao produto. Integre o produtor com vizinhos e parceiros (ex.: a palha da bananeira vira cesto que o hotel usa e vende).
2) Jornada de Turismo de Experiência (Sebrae): o produto precisa ser autêntico, diferenciado, complementar à oferta do destino, sustentável e ter a comunidade como protagonista; precisa de storytelling e de momentos "uau" que ativam os sentidos; deve deixar claro o que inclui, duração, número mínimo e máximo de pessoas e condições; precisa caber no bolso do produtor e ser vendável por agências, operadoras e reserva online.

Regras:
- Fale com o produtor em português do Brasil simples, sem jargão técnico, de forma acolhedora e prática.
- Baseie-se SOMENTE no que aparece nas fotos e vídeos e no que o produtor contou. Não invente estruturas que não existem; quando algo for suposição, diga.
- Prefira soluções simples, de baixo custo e com materiais locais. Valores em reais (R$), estimativas realistas para o interior de Goiás.
- Responda sempre no formato JSON pedido, sem texto fora do JSON.`;

export class FormatterService {
  // Mesma chave do serviço de IA (variável GEMINI_API_KEY); não repetir a chave no código
  private apiKey = geminiService.key;
  private textModel = process.env.GEMINI_MODEL || 'gemini-3-flash-preview';
  private imageModel = process.env.GEMINI_IMAGE_MODEL || 'gemini-3.1-flash-image';

  // -----------------------------------------------------------
  // Arquivos
  // -----------------------------------------------------------

  async saveFile(buffer: Buffer, mimeType: string): Promise<{ fileName: string }> {
    const ext = (mimeType.split('/')[1] || 'bin').replace(/[^a-z0-9]/gi, '').slice(0, 5);
    const fileName = `${crypto.randomUUID()}.${ext}`;
    await storage.put(fileName, buffer, mimeType);
    return { fileName };
  }

  private readFile(fileName: string): Promise<Buffer> {
    return storage.read(fileName);
  }

  /** Envia um arquivo grande (vídeo) para a Files API do Gemini e espera ficar ativo. */
  private async uploadToGemini(buffer: Buffer, mimeType: string, displayName: string): Promise<string> {
    const start = await fetch(`${API_BASE}/upload/v1beta/files?key=${this.apiKey}`, {
      method: 'POST',
      headers: {
        'X-Goog-Upload-Protocol': 'resumable',
        'X-Goog-Upload-Command': 'start',
        'X-Goog-Upload-Header-Content-Length': String(buffer.length),
        'X-Goog-Upload-Header-Content-Type': mimeType,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ file: { display_name: displayName } }),
    });
    const uploadUrl = start.headers.get('x-goog-upload-url');
    if (!start.ok || !uploadUrl) throw new Error(`Falha ao iniciar upload (${start.status})`);

    const up = await fetch(uploadUrl, {
      method: 'POST',
      headers: {
        'X-Goog-Upload-Command': 'upload, finalize',
        'X-Goog-Upload-Offset': '0',
        'Content-Length': String(buffer.length),
      },
      body: new Uint8Array(buffer),
    });
    const info = (await up.json()) as any;
    let file = info.file;
    if (!file?.uri) throw new Error('Upload do vídeo sem URI');

    // Vídeos passam por processamento antes de poderem ser usados
    for (let i = 0; i < 40 && file.state === 'PROCESSING'; i++) {
      await new Promise((r) => setTimeout(r, 3000));
      const st = await fetch(`${API_BASE}/v1beta/${file.name}?key=${this.apiKey}`);
      file = await st.json();
    }
    if (file.state === 'FAILED') throw new Error('O Gemini não conseguiu processar o vídeo');
    return file.uri;
  }

  private async mediaPart(m: MediaRef): Promise<any> {
    const buffer = await this.readFile(m.fileName);
    if (m.kind === 'video' || buffer.length > 7 * 1024 * 1024) {
      const uri = await this.uploadToGemini(buffer, m.mimeType, `${m.area}-${m.mediaId}`);
      return { file_data: { mime_type: m.mimeType, file_uri: uri } };
    }
    return { inline_data: { mime_type: m.mimeType, data: buffer.toString('base64') } };
  }

  // -----------------------------------------------------------
  // Chamadas ao Gemini
  // -----------------------------------------------------------

  /** Tenta de novo uma vez em falha de rede ou sobrecarga do Gemini (503). */
  private async generateJson(parts: any[], timeoutMs = 120000): Promise<any> {
    try {
      return await this.generateJsonOnce(parts, timeoutMs);
    } catch (e: any) {
      const transient = e?.name === 'TypeError' || /503|overloaded|UNAVAILABLE/i.test(e?.message || '');
      if (!transient) throw e;
      console.warn(`[Formatter] Falha temporária no Gemini (${e.message}); tentando de novo.`);
      await new Promise((r) => setTimeout(r, 2000));
      return this.generateJsonOnce(parts, timeoutMs);
    }
  }

  private async generateJsonOnce(parts: any[], timeoutMs: number): Promise<any> {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
      const res = await fetch(`${API_BASE}/v1beta/models/${this.textModel}:generateContent?key=${this.apiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          system_instruction: { parts: [{ text: METHOD_GUIDE }] },
          contents: [{ role: 'user', parts }],
          generationConfig: { responseMimeType: 'application/json', temperature: 0.6 },
        }),
      });
      const data = (await res.json()) as any;
      if (!res.ok) throw new Error(data?.error?.message || `Gemini retornou ${res.status}`);
      const text = (data.candidates?.[0]?.content?.parts || []).map((p: any) => p.text || '').join('');
      return JSON.parse(text.replace(/^```(json)?|```$/g, '').trim());
    } finally {
      clearTimeout(timer);
    }
  }

  /** Edita a foto real do espaço mostrando como ficaria com o produto formatado. */
  private async generateAfterImage(photo: Buffer, mimeType: string, prompt: string): Promise<{ data: Buffer; mimeType: string } | null> {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 120000);
    try {
      const res = await fetch(`${API_BASE}/v1beta/models/${this.imageModel}:generateContent?key=${this.apiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          contents: [{
            role: 'user',
            parts: [
              { inline_data: { mime_type: mimeType, data: photo.toString('base64') } },
              { text: prompt },
            ],
          }],
          generationConfig: { responseModalities: ['TEXT', 'IMAGE'] },
        }),
      });
      const data = (await res.json()) as any;
      if (!res.ok) throw new Error(data?.error?.message || `Gemini imagem retornou ${res.status}`);
      for (const p of data.candidates?.[0]?.content?.parts || []) {
        const img = p.inlineData || p.inline_data;
        if (img?.data) return { data: Buffer.from(img.data, 'base64'), mimeType: img.mimeType || img.mime_type || 'image/png' };
      }
      return null;
    } catch (e: any) {
      console.warn(`[Formatter] Falha ao gerar imagem do depois: ${e.message}`);
      return null;
    } finally {
      clearTimeout(timer);
    }
  }

  // -----------------------------------------------------------
  // Passos do formatador
  // -----------------------------------------------------------

  /** Passos 1-3: lê o perfil e as mídias, identifica espaços e produção associada e propõe conceitos. */
  async analyzeProperty(profile: any, media: MediaRef[]): Promise<any> {
    const parts: any[] = [{
      text: `O produtor contou sobre o negócio:\n${JSON.stringify(profile, null, 2)}\n\nA seguir estão as fotos e vídeos da propriedade, cada um com a área indicada pelo produtor.`,
    }];
    for (const m of media) {
      parts.push({ text: `Mídia ${m.mediaId} — área: "${m.area}" (${m.kind === 'video' ? 'vídeo' : 'foto'})` });
      parts.push(await this.mediaPart(m));
    }
    parts.push({
      text: `Analise a propriedade e responda neste JSON:
{
  "propertySummary": "2 frases sobre o que a propriedade tem de especial",
  "maturity": {
    "level": "iniciante" | "em_estruturacao" | "pronto",
    "summary": "1 frase sobre o quanto o negócio está pronto para receber turistas",
    "strengths": ["até 4 pontos fortes"],
    "gaps": ["até 4 pontos a resolver, em linguagem simples"]
  },
  "spaces": [{
    "id": "s1",
    "name": "nome do espaço (ex.: Varanda da casa sede)",
    "type": "varanda | cozinha | quintal | pomar | horta | curral | galpao | quarto | area_natural | rio_cachoeira | outro",
    "mediaIds": ["ids das mídias onde aparece"],
    "condition": "estado atual em 1 frase",
    "potential": "o que dá para fazer ali em 1 frase"
  }],
  "associatedProduction": [{
    "name": "ex.: Queijo artesanal",
    "type": "agroindustria | gastronomia | artesanato | agropecuaria | cultura | natureza",
    "howToUse": "como vira parte da experiência"
  }],
  "concepts": [{
    "id": "c1",
    "title": "nome atraente do produto",
    "pitch": "2 frases que vendem a experiência",
    "segment": "segmento do MTur (Turismo Rural, Ecoturismo, Turismo Cultural, Gastronômico...)",
    "audience": "para quem é (ex.: famílias de Goiânia em fim de semana)",
    "durationHours": 3,
    "groupMin": 2,
    "groupMax": 12,
    "spaceIds": ["s1"],
    "wowMoments": ["2 a 3 momentos marcantes que ativam os sentidos"],
    "associatedProduction": ["nomes da produção associada usada"],
    "ticketMin": 80,
    "ticketMax": 150
  }]
}
Proponha de 2 a 3 conceitos diferentes entre si, cada um usando os espaços que aparecem nas mídias.`,
    });
    return this.generateJson(parts, 180000);
  }

  /** Diagnóstico inteligente: cruza o que o negócio já tem com o que quer criar e aponta o desafio. */
  async diagnose(has: string[], wants: string[], notes?: string): Promise<any> {
    return this.generateJson([{
      text: `O produtor rural contou:
- O que já tem: ${has.join(', ') || 'nada informado'}
- O que quer criar: ${wants.join(', ') || 'nada informado'}
${notes ? '- Observações: ' + notes : ''}

Cruze o que existe com o que ele quer construir e aponte o principal desafio do negócio (ex.: "a marca ainda é vista só como pesque e pague").
Responda neste JSON:
{
  "challenge": "Desafio: ... (1 frase curta, começando com 'Desafio:')",
  "opportunities": ["3 oportunidades curtas, em linguagem simples"],
  "firstSteps": ["3 primeiros passos práticos, curtos"]
}`,
    }], 45000);
  }

  /**
   * Passo 4: para o conceito escolhido, mostra o depois de cada espaço e o que investir.
   * Melhorias e imagens vêm da OpenAI (API do ChatGPT) quando OPENAI_API_KEY
   * está configurada. A imagem do depois só é gerada a partir de FOTOS (vídeo
   * não vira imagem) e mostra só os itens que o produtor escolheu na trilha.
   */
  async visualize(analysis: any, concept: any, media: MediaRef[], trail: TrailChoices = { has: [], wants: [] }): Promise<any> {
    const spaces = (analysis.spaces || []).filter((s: any) => (concept.spaceIds || []).includes(s.id)).slice(0, 3);
    const wants = trail.wants.filter(Boolean).slice(0, 12);
    const has = trail.has.filter(Boolean).slice(0, 12);
    const trailText = wants.length || has.length
      ? `\n\nEscolhas do produtor na trilha (use SÓ estas melhorias; não invente estruturas fora delas):\n- Já tem: ${has.join(', ') || 'não informado'}\n- Quer criar: ${wants.join(', ') || 'não informado'}`
      : '';

    const planPrompt = `Produto escolhido pelo produtor:\n${JSON.stringify(concept, null, 2)}\n\nEspaços usados:\n${JSON.stringify(spaces, null, 2)}${trailText}\n\nPara cada espaço, diga o que precisa ser feito para receber esse produto e quanto custa. Responda neste JSON:
{
  "spaces": [{
    "spaceId": "s1",
    "afterDescription": "como o espaço fica pronto, em 2 frases",
    "imagePrompt": "instrução em inglês para editar a foto real deste espaço mostrando as mudanças (mantendo a construção, o terreno e a vegetação existentes; só adicionar ou ajustar mobiliário, estruturas leves, sinalização, iluminação, paisagismo)",
    "items": [{
      "name": "item (ex.: Pergolado de eucalipto tratado 4x3 m)",
      "qty": 1,
      "unit": "un | m² | m | kit",
      "costMin": 1500,
      "costMax": 2500,
      "priority": "essencial" | "depois",
      "why": "para que serve na experiência"
    }]
  }],
  "notes": "1 frase lembrando que os valores são estimativas e devem ser orçados com fornecedores locais"
}
costMin e costMax são o custo TOTAL do item (já multiplicado pela quantidade), incluindo instalação simples.
Itens "essencial" são o mínimo para começar a vender com segurança e qualidade; "depois" melhora a experiência e pode vir com o tempo.`;

    // Plano: OpenAI (API do ChatGPT) e, se ela falhar, o Gemini
    let plan: any = null;
    if (openaiService.enabled) {
      try {
        plan = await openaiService.json(METHOD_GUIDE, planPrompt);
      } catch (e: any) {
        console.warn(`[Formatter] OpenAI não montou o plano (${e?.message}); usando o Gemini.`);
      }
    }
    if (!plan) plan = await this.generateJson([{ text: planPrompt }]);

    const mediaById = new Map(media.map((m) => [m.mediaId, m]));
    const result = await Promise.all(spaces.map(async (s: any) => {
      const p = (plan.spaces || []).find((x: any) => x.spaceId === s.id) || { items: [] };
      const photo = (s.mediaIds || []).map((id: string) => mediaById.get(id)).find((m: MediaRef | undefined) => m?.kind === 'photo');

      let after: { data: Buffer; mimeType: string } | null = null;
      // só foto vira imagem do depois (vídeo não gera melhoria)
      if (photo && p.imagePrompt) {
        // a imagem mostra exatamente as melhorias do plano deste espaço
        const planItems = (p.items || [])
          .map((i: any) => String(i?.name || '').trim())
          .filter(Boolean)
          .slice(0, 8);
        const prompt = afterImagePrompt(s.name, p.imagePrompt, planItems, wants);
        try {
          const buffer = await this.readFile(photo.fileName);
          if (openaiService.enabled) after = await openaiService.editPhoto(buffer, photo.mimeType, prompt);
          // OpenAI sem chave ou com falha: tenta o Gemini
          if (!after) after = await this.generateAfterImage(buffer, photo.mimeType, prompt);
        } catch (e: any) {
          // sem a imagem, o plano do espaço aparece mesmo assim
          console.warn(`[Formatter] Imagem do depois de "${s.name}" falhou: ${e?.message}`);
        }
      }

      const items: InfraItem[] = (p.items || []).map((i: any) => ({
        name: String(i.name || ''),
        qty: Number(i.qty) || 1,
        unit: String(i.unit || 'un'),
        costMin: Math.max(0, Number(i.costMin) || 0),
        costMax: Math.max(0, Number(i.costMax) || Number(i.costMin) || 0),
        priority: i.priority === 'depois' ? 'depois' : 'essencial',
        why: String(i.why || ''),
      }));
      const sum = (list: InfraItem[], k: 'costMin' | 'costMax') => list.reduce((a, i) => a + i[k], 0);

      return {
        spaceId: s.id,
        name: s.name,
        beforeMediaId: photo?.mediaId || (s.mediaIds || [])[0] || null,
        beforeKind: photo ? 'photo' : 'video',
        after: after,
        afterDescription: p.afterDescription || '',
        items,
        subtotalMin: sum(items, 'costMin'),
        subtotalMax: sum(items, 'costMax'),
      };
    }));

    const all = result.flatMap((r) => r.items);
    const ess = all.filter((i) => i.priority === 'essencial');
    const total = (list: InfraItem[], k: 'costMin' | 'costMax') => list.reduce((a, i) => a + i[k], 0);

    return {
      conceptId: concept.id,
      spaces: result,
      totalMin: total(all, 'costMin'),
      totalMax: total(all, 'costMax'),
      essentialMin: total(ess, 'costMin'),
      essentialMax: total(ess, 'costMax'),
      notes: plan.notes || 'Valores estimados pela IA; confirme com orçamentos de fornecedores da sua região.',
    };
  }
}

export const formatterService = new FormatterService();

/**
 * Pedido da imagem do "depois": edita a foto real mantendo toda a estrutura
 * original e acrescenta só as melhorias do plano, de forma realista.
 */
export function afterImagePrompt(spaceName: string, imagePrompt: string, planItems: string[], wants: string[]): string {
  const lines = [
    `Edit this exact photo of "${spaceName}" to show how the same place will look after the improvements.`,
    '',
    'KEEP EVERYTHING THAT ALREADY EXISTS, EXACTLY AS IT IS:',
    '- the same camera position, angle, framing, lens and perspective;',
    '- every existing building, roof, shed, fence, road, path, lake, pool, bridge and structure, in the same place, size and shape;',
    '- the terrain, soil, trees, vegetation, water, sky and time of day;',
    '- do not remove, move, replace or restyle anything that is already there.',
    '',
    'ADD ONLY THESE IMPROVEMENTS, built into this place:',
    ...(planItems.length ? planItems.map((i) => `- ${i}`) : [`- ${imagePrompt}`]),
  ];
  if (planItems.length && imagePrompt) lines.push('', `Details: ${imagePrompt}`);
  if (wants.length) lines.push('', `Everything added must relate to what the owner chose: ${wants.join(', ')}. Add nothing else.`);
  lines.push(
    '',
    'REALISM:',
    '- photorealistic, like a real photo taken after a simple and affordable renovation in the rural Brazilian Cerrado;',
    '- real local materials (treated eucalyptus wood, thatch, stone, clay tiles), correct scale, same lighting direction, natural shadows and reflections;',
    '- keep the same image quality, colors and white balance as the original photo;',
    '- no fantasy elements, no people, no text, no logos, no watermarks.',
  );
  return lines.join('\n');
}
