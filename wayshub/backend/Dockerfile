FROM node:14-alpine

WORKDIR /usr/src/app

# Install dependencies
RUN apk update && apk upgrade --no-cache

COPY package*.json ./

RUN npm ci \
    && npm cache clean --force

COPY --chown=node:node . .

USER node

RUN npm install

EXPOSE 5000

CMD ["node", "index.js"]
