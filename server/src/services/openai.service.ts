/**
 * OpenAI (API do ChatGPT): gera as melhorias de cada espaço (texto em JSON)
 * e edita a foto real mostrando como fica depois.
 *
 * Só trabalha com FOTOS: vídeo não vira imagem de melhoria.
 *
 * Variáveis:
 *   OPENAI_API_KEY      chave da API da OpenAI
 *   OPENAI_MODEL        modelo de texto (padrão: gpt-4.1-mini)
 *   OPENAI_IMAGE_MODEL  modelo de imagem (padrão: gpt-image-1)
 */
const API = 'https://api.openai.com/v1';

// Formatos de foto que a edição de imagem aceita
const EDITABLE = new Set(['image/png', 'image/jpeg', 'image/jpg', 'image/webp']);

export class OpenAIService {
  private get key() {
    return process.env.OPENAI_API_KEY || '';
  }
  private get textModel() {
    return process.env.OPENAI_MODEL || 'gpt-4.1-mini';
  }
  private get imageModel() {
    return process.env.OPENAI_IMAGE_MODEL || 'gpt-image-1';
  }

  /** true quando a chave da OpenAI está configurada */
  get enabled() {
    return this.key.length > 0;
  }

  /** Conversa com o modelo de texto e devolve o JSON pedido. */
  async json(system: string, user: string, timeoutMs = 120000): Promise<any> {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
      const res = await fetch(`${API}/chat/completions`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${this.key}` },
        signal: controller.signal,
        body: JSON.stringify({
          model: this.textModel,
          temperature: 0.6,
          response_format: { type: 'json_object' },
          messages: [
            { role: 'system', content: system },
            { role: 'user', content: user },
          ],
        }),
      });
      const data = (await res.json()) as any;
      if (!res.ok) throw new Error(data?.error?.message || `OpenAI retornou ${res.status}`);
      const text: string = data.choices?.[0]?.message?.content || '{}';
      return JSON.parse(text.replace(/^```(json)?|```$/g, '').trim());
    } finally {
      clearTimeout(timer);
    }
  }

  /**
   * Edita a foto real do espaço com as melhorias. Devolve null se a foto
   * não puder ser editada ou se a OpenAI falhar (o resto do plano segue).
   */
  async editPhoto(photo: Buffer, mimeType: string, prompt: string): Promise<{ data: Buffer; mimeType: string } | null> {
    if (!EDITABLE.has(mimeType)) {
      console.warn(`[OpenAI] Formato ${mimeType} não pode ser editado; pulando a imagem.`);
      return null;
    }
    try {
      // alta fidelidade: preserva a estrutura e os detalhes da foto enviada
      return await this.editOnce(photo, mimeType, prompt, true);
    } catch (e: any) {
      if (/input_fidelity/i.test(e?.message || '')) {
        // conta ou modelo sem esse recurso: tenta de novo sem ele
        try {
          return await this.editOnce(photo, mimeType, prompt, false);
        } catch (e2: any) {
          console.warn(`[OpenAI] Falha ao gerar a imagem do depois: ${e2.message}`);
          return null;
        }
      }
      console.warn(`[OpenAI] Falha ao gerar a imagem do depois: ${e.message}`);
      return null;
    }
  }

  private async editOnce(photo: Buffer, mimeType: string, prompt: string, highFidelity: boolean): Promise<{ data: Buffer; mimeType: string } | null> {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 180000);
    try {
      const ext = mimeType === 'image/png' ? 'png' : mimeType === 'image/webp' ? 'webp' : 'jpg';
      const form = new FormData();
      form.append('model', this.imageModel);
      form.append('image', new Blob([new Uint8Array(photo)], { type: mimeType }), `espaco.${ext}`);
      form.append('prompt', prompt);
      form.append('size', 'auto');
      form.append('quality', 'high');
      if (highFidelity) form.append('input_fidelity', 'high');
      form.append('n', '1');

      const res = await fetch(`${API}/images/edits`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${this.key}` },
        body: form,
        signal: controller.signal,
      });
      const data = (await res.json()) as any;
      if (!res.ok) throw new Error(data?.error?.message || `OpenAI imagem retornou ${res.status}`);
      const b64 = data.data?.[0]?.b64_json;
      return b64 ? { data: Buffer.from(b64, 'base64'), mimeType: 'image/png' } : null;
    } finally {
      clearTimeout(timer);
    }
  }
}

export const openaiService = new OpenAIService();
