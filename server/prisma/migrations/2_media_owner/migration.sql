-- Dono de cada foto, vídeo ou imagem gerada (só ele pode ver)
ALTER TABLE "media_assets" ADD COLUMN "userId" TEXT;
CREATE INDEX "media_assets_userId_idx" ON "media_assets"("userId");
