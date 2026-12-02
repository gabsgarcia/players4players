# Production image for Render (free plan). Ruby 2.7 + Node 16 for Webpacker 4.
FROM ruby:2.7.8-bullseye

ENV RAILS_ENV=production \
    NODE_ENV=production \
    RAILS_SERVE_STATIC_FILES=true \
    RAILS_LOG_TO_STDOUT=true \
    BUNDLE_WITHOUT="development:test" \
    BUNDLE_DEPLOYMENT=1

# Node 16 straight from nodejs.org (Webpacker 4 doesn't build on newer Node)
ARG NODE_VERSION=16.20.2
RUN curl -fsSL https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz \
      | tar -xJ -C /usr/local --strip-components=1 \
 && npm install -g yarn@1.22.22

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN gem install bundler -v 2.2.23 && bundle install --jobs 4

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile --production=false

COPY . .

# Compile Sprockets CSS and Webpacker JS (a dummy key is enough to boot Rails here)
RUN SECRET_KEY_BASE=precompile_only DATABASE_URL=postgres://user:pass@localhost/dummy \
    bundle exec rails assets:precompile \
 && rm -rf node_modules tmp/cache

EXPOSE 3000
CMD ["bin/render-start"]
