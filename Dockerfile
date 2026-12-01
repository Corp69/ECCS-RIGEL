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
# Railway enruta el dominio al puerto 8080; main.ts lee process.env.PORT
ENV PORT=8080

COPY --from=build /app/package.json /app/package-lock.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist

EXPOSE 8080

CMD ["node", "dist/main"]
