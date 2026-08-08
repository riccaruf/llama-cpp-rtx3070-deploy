# Setup sulla macchina target (RTX 3070 8GB + 40GB RAM)

## 1. Prerequisiti
- Driver NVIDIA installato, CUDA toolkit disponibile (`nvcc --version`)
- Verifica GPU: `nvidia-smi`

## 2. Sincronizzare il progetto
Copia questa cartella (o `git clone`) sulla macchina target. I file rilevanti:
- `deploy/profiles/target.env` — parametri già impostati per la RTX 3070
- `deploy/build.sh`, `deploy/download-model.sh`, `deploy/run-server.sh`

Prima di buildare, verifica/aggiorna in `deploy/profiles/target.env`:
- `THREADS` = numero di core **fisici** della CPU target (non thread logici)

## 3. Build con CUDA
```bash
./deploy/build.sh target
```
Compila in `build-target/` con `-DGGML_CUDA=ON`.

## 4. Scaricare il modello
```bash
./deploy/download-model.sh target
```
Scarica Qwen2.5-32B-Instruct Q4_K_M (~20GB) in `models/`.

## 5. Avviare il server API (OpenAI-compatible)
```bash
./deploy/run-server.sh target
```
Espone `http://<host>:8080/v1/chat/completions` (e altri endpoint OpenAI-style).

## 6. Tuning fine di `-ngl` (deploy/profiles/target.env)
In un secondo terminale:
```bash
watch -n 1 nvidia-smi
```
Dopo il caricamento del modello, guarda `Memory-Usage`:
- **< 6.8 GB** → aumenta `NGL` di 2-3 in `target.env`, rilancia il server
- **> 7.5 GB o OOM CUDA** → riduci `NGL` di 2
- Rallentamento drastico dopo pochi token → KV cache satura: verifica che `FLASH_ATTN=true`, oppure riduci `CTX_SIZE`

## 7. Cambiare modello
Modifica `MODEL_PATH` e `MODEL_URL` in `deploy/profiles/target.env`, poi:
```bash
./deploy/download-model.sh target
./deploy/run-server.sh target
```
