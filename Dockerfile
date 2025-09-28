# Gunakan base image Node.js versi 22 yang ramping
FROM node:22-slim

# Instal dependensi yang dibutuhkan oleh aplikasi (FFmpeg dan Git)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Tentukan direktori kerja di dalam container
WORKDIR /app

# Salin file package.json dan package-lock.json terlebih dahulu
# Ini memanfaatkan cache Docker agar tidak perlu npm install setiap ada perubahan kode
COPY package*.json ./

# Instal dependensi aplikasi
RUN npm install

# Salin sisa kode aplikasi ke dalam direktori kerja
COPY . .

# Jalankan script untuk generate secret key
RUN npm run generate-secret

# Beritahu Docker bahwa aplikasi akan berjalan di port 7575
EXPOSE 7575

# Perintah untuk menjalankan aplikasi menggunakan pm2-runtime
# pm2-runtime dirancang khusus untuk berjalan di dalam container
CMD ["npx", "pm2-runtime", "app.js", "--name", "teknoytl"]