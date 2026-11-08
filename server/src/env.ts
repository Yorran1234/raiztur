/**
 * Carrega o .env e limpa as variáveis antes de qualquer serviço ler.
 *
 * Erros comuns ao colar no Portainer: "=valor" (o "=" duplicado),
 * espaços sobrando ou aspas em volta. Ex.: GEMINI_MODEL="=gemini-3-flash"
 * vira gemini-3-flash.
 *
 * Importe este arquivo ANTES de tudo no server.ts.
 */
import dotenv from 'dotenv';

dotenv.config();

const KEYS = [
  'GEMINI_API_KEY', 'GEMINI_MODEL', 'GEMINI_IMAGE_MODEL',
  'OPENAI_API_KEY', 'OPENAI_MODEL', 'OPENAI_IMAGE_MODEL',
  'R2_ENDPOINT', 'R2_BUCKET', 'R2_PREFIX', 'R2_ACCESS_KEY_ID', 'R2_SECRET_ACCESS_KEY',
  'JWT_SECRET', 'UPLOAD_DIR', 'MAX_UPLOAD_MB',
];

for (const k of KEYS) {
  const raw = process.env[k];
  if (raw === undefined) continue;
  const clean = raw.trim().replace(/^=+/, '').trim().replace(/^(['"])(.*)\1$/, '$2').trim();
  if (clean !== raw) console.warn(`⚠️  ${k} tinha caracteres sobrando (=, espaço ou aspas); usando o valor limpo.`);
  if (clean) process.env[k] = clean;
  else delete process.env[k];
}
