FROM node:20 as builder

# route all github ssh deps over https (no ssh key in build)
RUN git config --global url."https://github.com/".insteadOf "ssh://git@github.com/" && git config --global url."https://github.com/".insteadOf "git@github.com:"

WORKDIR /app

# set default node env
ARG NODE_ENV=PROD
ARG PORT=3000

ENV NODE_ENV=${NODE_ENV}
ENV PORT=${PORT}
ENV REDIS_HOST=${REDIS_HOST}
ENV REDIS_PORT=${REDIS_PORT}
ENV REDIS_PASSWORD=${REDIS_PASSWORD}

ENV NPM_CONFIG_LOGLEVEL=warn

# copy project definition/dependencies files, for better reuse of layers
COPY package*.json ./

# install dependencies here, for better reuse of layers
RUN npm install --legacy-peer-deps && npm cache clean --force

# copy all sources in the container (exclusions in .dockerignore file)
COPY . .

# build from sources
RUN npm run build

# exposed port/s
EXPOSE 3000

CMD [ "npm", "start" ]
