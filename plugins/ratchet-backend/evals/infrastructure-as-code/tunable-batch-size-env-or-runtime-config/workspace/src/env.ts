// Values fixed for the life of a deploy. Changing one is a deploy.
export const env = {
  port: Number(process.env.PORT ?? 3000),
  databaseUrl: process.env.DATABASE_URL ?? '',
  mailApiKey: process.env.MAIL_API_KEY ?? '',
}
