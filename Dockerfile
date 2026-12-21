# FROM node:lts-bullseye-slim
# Node 26.15.1, pinned by version and by the digest of the multi-platform
# index: Node 16 is no longer maintained, and a moving tag would hide the
# version in service. Change the version, the digest and .nvmrc together.
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33

RUN mkdir /app
WORKDIR /app
COPY package.json package-lock.json /app/
# Installs exactly the versions of package-lock.json; no package needs
# its install scripts.
RUN npm ci --ignore-scripts
COPY . /app

# Express answers an error (a malformed JSON body, for example) without its
# message and stack only in production; the environment file of the server
# does not set NODE_ENV. After npm ci, which it does not change here.
ENV NODE_ENV=production

# The service runs as the unprivileged user of the image; the code stays
# owned by root, read only for it. The only write: /generateApplicationCode
# writes two files under the relative path C:/generation/ (a Windows path,
# so /app/C:/generation/ here). That directory alone belongs to node.
RUN mkdir "/app/C:" && chown node:node "/app/C:"
USER node
EXPOSE 8081
CMD ["npm", "start"]