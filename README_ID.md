# Aplikasi Blog Microservice Go

Aplikasi blog berbasis microservices yang dibangun dengan Go, Gin, dan GORM. Aplikasi ini memiliki layanan Gateway, layanan Autentikasi (Auth), dan layanan Post, yang diatur menggunakan Docker Compose.

## Arsitektur

*   **Layanan Gateway** (Port 3003): Titik masuk (entry point) untuk semua request. Mengarahkan traffic ke layanan Auth dan Post.
*   **Layanan Auth** (Port 3001): Menangani pendaftaran user dan login (JWT).
*   **Layanan Post** (Port 3002): Menangani pembuatan dan pengambilan postingan blog.
*   **MySQL**: Database untuk kedua layanan.
*   **phpMyAdmin** (Port 3004): Antarmuka manajemen database.

## Instalasi & Pengaturan

1.  **Prasyarat**: Pastikan Anda sudah menginstall Docker dan Docker Compose.
2.  **Jalankan Layanan**:
    ```bash
    docker-compose up -d --build
    ```
    Perintah ini akan membuild binary Go dan menjalankan semua container.

## Dokumentasi API

Semua request harus dikirim ke URL Gateway: `http://localhost:3003`.

### 1. Autentikasi (Auth)

#### Daftar (Register)
Membuat akun user baru.

*   **Endpoint**: `POST /auth/register`
*   **Body** (JSON):
    *   `email` (string, wajib): Alamat email user.
    *   `password` (string, wajib): Password user (minimal 6 karakter).
*   **Contoh**:
    ```json
    {
      "email": "user@example.com",
      "password": "secretpassword"
    }
    ```

#### Masuk (Login)
Otentikasi dan mendapatkan token JWT.

*   **Endpoint**: `POST /auth/login`
*   **Body** (JSON):
    *   `email` (string, wajib): Email yang terdaftar.
    *   `password` (string, wajib): Password.
*   **Respon**:
    ```json
    {
      "token": "eyJhbGciOiJIUzI1Ni..."
    }
    ```

### 2. Postingan (Protected)

**Penting**: Endpoint ini memerlukan garing belakang (`/`) dan token JWT yang valid di header `Authorization`.

**Header**:
*   `Authorization`: `Bearer <token_anda_disini>`

#### Buat Postingan
Membuat postingan blog baru.

*   **Endpoint**: `POST /posts/`
*   **Body** (JSON):
    *   `title` (string, wajib): Judul postingan.
    *   `content` (string, wajib): Isi konten postingan.
*   **Contoh**:
    ```json
    {
      "title": "Postingan Pertamaku",
      "content": "Halo dunia dari microservices!"
    }
    ```

#### Ambil Postingan
Mengambil semua postingan blog.

*   **Endpoint**: `GET /posts/`
*   **Respon**:
    ```json
    [
      {
        "id": 1,
        "title": "Postingan Pertamaku",
        "content": "Halo dunia dari microservices!",
        "author_id": 1,
        "created_at": "..."
      }
    ]
    ```

## Pengujian

### Script Pengujian Otomatis
Telah disediakan script praktis `test_api.sh` untuk menjalankan tes alur lengkap (Daftar -> Login -> Buat Post -> Ambil Post).

```bash
chmod +x test_api.sh
./test_api.sh
```

### Pengujian Manual dengan cURL

**1. Daftar**
```bash
curl -X POST http://localhost:3003/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'
```

**2. Login & Simpan Token**
```bash
TOKEN=$(curl -s -X POST http://localhost:3003/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}' | jq -r .token)
echo $TOKEN
```

**3. Buat Postingan (Perhatikan tanda slash di akhir)**
```bash
curl -X POST http://localhost:3003/posts/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title": "Post Manual", "content": "Cek pakai curl manual"}'
```

**4. Ambil Postingan**
```bash
curl -X GET http://localhost:3003/posts/ \
  -H "Authorization: Bearer $TOKEN"
```
