# Etapa de build
FROM node:24-alpine AS build
WORKDIR /app

# Copiar manifiestos de npm (NO yarn: este proyecto usa package-lock.json)
COPY package.json package-lock.json ./

RUN npm ci

COPY . .

RUN npm run build

# Eliminar devDependencies, solo queda lo de producción
RUN npm prune --omit=dev

# Etapa final
FROM node:24-alpine
WORKDIR /app

ENV NODE_ENV=production

COPY --from=build /app/package.json /app/package-lock.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist

# Puerto de la app (main.ts usa process.env.PORT ?? 3000)
EXPOSE 3000

CMD ["node", "dist/main"]
