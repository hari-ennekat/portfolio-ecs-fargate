FROM nginx:1.25-alpine

LABEL org.opencontainers.image.title="portfolio-ecs-fargate"
LABEL org.opencontainers.image.description="Static portfolio served by Nginx on Amazon ECS Fargate"
LABEL org.opencontainers.image.source="https://github.com/example/portfolio-ecs-fargate"

# Ensure non-root ownership of app files.
RUN mkdir -p /usr/share/nginx/html && chown -R nginx:nginx /usr/share/nginx/html

COPY nginx.conf /etc/nginx/nginx.conf
COPY --chown=nginx:nginx index.html /usr/share/nginx/html/index.html
COPY --chown=nginx:nginx assets /usr/share/nginx/html/assets

USER nginx
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD wget -qO- http://127.0.0.1:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
