# TOMATODOC Backend — Hugging Face par FREE deploy (demo ke liye)

Demo ke din laptop, USB cable ya WiFi ki zaroorat nahi hogi — backend
internet par chalega aur app kahin se bhi connect kar legi.

## Kyun Hugging Face (aur Render kyun nahi)

- **Hugging Face Spaces — FREE, koi card nahi chahiye.** Free CPU machine
  (2 CPU, 16 GB RAM) TensorFlow model aaram se chala leti hai.
- **Render free NAHI chalega** — sirf 512 MB RAM milti hai, TensorFlow
  load hote hi crash ho jayega. Is liye waqt zaya na karein.

## Step 1 — Hugging Face account

1. https://huggingface.co kholo, **Sign Up** karo (free hai, email se).
2. Login kar lo.

## Step 2 — Space banao

1. Upar **+ New → Space** par click karo.
2. **Space name:** `tomatodoc-backend` (ya apni marzi ka naam).
3. **SDK:** `Docker` chuno.
4. **Hardware:** `CPU basic` (FREE) rehne do.
5. **Visibility: Public** rakhna — warna app connect nahi kar payegi.
   (Gemini key Secret mein hogi, wo public nahi hoti. Model file public
   ho jayegi — demo ke liye theek hai.)
6. **Create Space** dabao.

## Step 3 — Files upload karo

Space ke **Files** tab mein jao → **Add file → Upload files**:

- `Dockerfile`
- `requirements.txt`
- `.dockerignore`
- `Backend/` folder (poora)
- `Models/` folder (poora)

Ye sab files is GitHub repo mein maujood hain (`haroon048/TOMATODOC`).
GitHub se ZIP download kar lo (Code → Download ZIP), extract karo, phir
upar wali files/folders drag kar do.

## Step 4 — Gemini key (Secret)

1. Space ke **Settings → Variables and secrets → New secret**.
2. **Name:** `GEMINI_API_KEY`
3. **Value:** apne laptop ki `Backend/.env` file mein jo key hai, wohi.
4. Save karo.

> Key na bhi dali to Scan chalega — backend ka local fallback hai.
> Lekin key ke saath result zyada behtar hota hai.

## Step 5 — Build ka wait karo

Space khud build karega. **Pehli baar 15–30 minute** lag sakte hain
(TensorFlow bara hai). Status **Running** ho jaye to tayyar hai.

## Step 6 — Test karo (browser mein)

Ye URL kholo (apna username/space-naam badal lo):

```
https://haroon048-tomatodoc-backend.hf.space/health
```

Ye aana chahiye:

```json
{"status":"healthy","model_loaded":true,...}
```

## Step 7 — App mein URL lagao

1. Phone mein app kholo → **Settings → Backend / Server**.
2. Ye URL paste karo (bina `/health` ke):

```
https://haroon048-tomatodoc-backend.hf.space
```

3. **Save** dabao.
4. Ab **Scan** karo — laptop/USB ki zaroorat nahi, kisi bhi WiFi ya
   mobile data par chalega.

## Demo din ki tips (zaroor parhna)

- **Space sota hai:** free Space kuch der use na ho to so jata hai.
  Demo se **5 minute pehle** `/health` wala link khol lo — Space jaag
  jayega, phir Scan foran chalega.
- **Pehla Scan 30–60 second** le sakta hai (cold start). Sir ko pehle
  ye bata dena, ya demo se pehle aik dafa Scan kar ke "garam" kar lo.
- **Laptop band bhi ho to chalega** — backend Hugging Face par hai.

## Backup plan (agar deploy mein masla ho)

Laptop + phone aik hi WiFi par, backend chalao:

```
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

App → Settings → Backend / Server mein laptop ka WiFi IP likho:

```
http://192.168.x.x:8000
```

(Laptop ka IP `ipconfig` se milta hai. University WiFi par ye kabhi
kabhi block hota hai — is liye deploy wala plan pehle try karo.)
