# API Documentation Guide

## Postman Collection

Import the collection file:

- `doc/Genbo-API.postman_collection.json`

Set variables in Postman:

- `baseUrl` = `http://localhost:8800`
- `accessToken` = token from `Auth - Login` response

## Swagger (Laravel)

Swagger UI is available at:

- `http://localhost:8800/api`

Generate/re-generate docs from Laravel project root:

```bash
cd api
php artisan l5-swagger:generate
```

The OpenAPI annotations source is:

- `api/app/Swagger/OpenApiSpec.php`
