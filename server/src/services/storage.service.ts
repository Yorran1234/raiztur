/**
 * Armazenamento de fotos, vídeos e imagens geradas pela IA.
 *
 * Com R2 configurado (Cloudflare R2, API compatível com S3), os arquivos vão
 * para o bucket. Sem R2, ficam no disco (UPLOAD_DIR), como antes.
 * Na leitura, se o arquivo não estiver no R2, procura no disco: assim as
 * mídias antigas, salvas antes da mudança, continuam abrindo.
 *
 * Variáveis:
 *   R2_ENDPOINT          https://<account_id>.r2.cloudflarestorage.com
 *   R2_BUCKET            raiztur
 *   R2_ACCESS_KEY_ID     chave do token de API do R2
 *   R2_SECRET_ACCESS_KEY segredo do token de API do R2
 *   R2_PREFIX            pasta dentro do bucket (padrão: media)
 */
import fs from 'fs';
import path from 'path';
import { Readable } from 'stream';
import { S3Client, PutObjectCommand, GetObjectCommand } from '@aws-sdk/client-s3';

export const UPLOAD_DIR = path.resolve(process.env.UPLOAD_DIR || './uploads');
fs.mkdirSync(UPLOAD_DIR, { recursive: true });

const endpoint = process.env.R2_ENDPOINT?.replace(/\/+$/, '');
const bucket = process.env.R2_BUCKET || 'raiztur';
const prefix = (process.env.R2_PREFIX ?? 'media').replace(/^\/+|\/+$/g, '');
const accessKeyId = process.env.R2_ACCESS_KEY_ID;
const secretAccessKey = process.env.R2_SECRET_ACCESS_KEY;

const s3 =
  endpoint && accessKeyId && secretAccessKey
    ? new S3Client({ region: 'auto', endpoint, credentials: { accessKeyId, secretAccessKey } })
    : null;

const keyOf = (fileName: string) => (prefix ? `${prefix}/` : '') + path.basename(fileName);
const localPath = (fileName: string) => path.join(UPLOAD_DIR, path.basename(fileName));

function isNotFound(e: any) {
  return e?.name === 'NoSuchKey' || e?.$metadata?.httpStatusCode === 404;
}

export const storage = {
  /** true quando os arquivos vão para o R2 */
  get usingR2() {
    return s3 !== null;
  },

  async put(fileName: string, buffer: Buffer, mimeType: string): Promise<void> {
    if (!s3) {
      await fs.promises.writeFile(localPath(fileName), buffer);
      return;
    }
    await s3.send(new PutObjectCommand({ Bucket: bucket, Key: keyOf(fileName), Body: buffer, ContentType: mimeType }));
  },

  /** Arquivo inteiro na memória (para mandar à IA). */
  async read(fileName: string): Promise<Buffer> {
    if (s3) {
      try {
        const out = await s3.send(new GetObjectCommand({ Bucket: bucket, Key: keyOf(fileName) }));
        return Buffer.from(await out.Body!.transformToByteArray());
      } catch (e) {
        if (!isNotFound(e)) throw e;
      }
    }
    return fs.promises.readFile(localPath(fileName));
  },

  /** Fluxo para enviar ao navegador; null se o arquivo não existe. */
  async stream(fileName: string): Promise<{ body: Readable; size?: number } | null> {
    if (s3) {
      try {
        const out = await s3.send(new GetObjectCommand({ Bucket: bucket, Key: keyOf(fileName) }));
        return { body: out.Body as Readable, size: out.ContentLength };
      } catch (e) {
        if (!isNotFound(e)) throw e;
      }
    }
    const p = localPath(fileName);
    if (!fs.existsSync(p)) return null;
    return { body: fs.createReadStream(p), size: fs.statSync(p).size };
  },
};

if (s3) console.log(`🗂️  Mídias no Cloudflare R2: ${bucket}/${prefix}`);
else console.log(`🗂️  Mídias no disco: ${UPLOAD_DIR} (defina R2_* para usar o Cloudflare R2)`);
