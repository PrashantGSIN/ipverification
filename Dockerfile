# Use nginx alpine for a lightweight container
FROM nginx:alpine

# Remove default nginx website
RUN rm -rf /usr/share/nginx/html/*

# Create the well-known directory structure
RUN mkdir -p /usr/share/nginx/html/.well-known/pki-validation

# Copy the DVC file
COPY well-known/pki-validation/gsdv.txt /usr/share/nginx/html/.well-known/pki-validation/

# Copy nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Expose port 80
EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
