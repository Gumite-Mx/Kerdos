# Configuración de Google Sign-In para Kerdos

> Basado en: Flutter 3.29.2 + Supabase Auth + Google Sign-In Android

---

## SHA-1 Fingerprint (Debug)

```
C5:56:1C:CA:8A:B9:70:B6:AA:59:7A:E2:8E:C8:49:6F:28:A3:A3:C1
```

---

## Paso 1: Google Cloud Console

1. Ve a https://console.cloud.google.com/
2. Crea un proyecto nuevo o selecciona uno existente (nombre sugerido: **Kerdos**)
3. Ve a **APIs & Services → Library**
4. Busca **"Google Sign-In"** y habilítala (o Google Identity Services)
5. También habilita **Google People API** (para obtener datos del perfil)

---

## Paso 2: Pantalla de Consentimiento OAuth

1. **APIs & Services → OAuth consent screen**
2. Selecciona **External** (para que cualquier cuenta Google pueda iniciar sesión)
3. Llena:
   - **App name:** `Kerdos`
   - **User support email:** Tu correo
   - **Developer contact info:** Tu correo
4. **Scopes:** Agrega estos 2 scopes:
   - `.../auth/userinfo.email`
   - `.../auth/userinfo.profile`
5. **Test users:** Agrega tu correo personal para pruebas
6. Guarda

---

## Paso 3: Crear Credenciales

### 3.1 Web Client ID (para Supabase)

1. **APIs & Services → Credentials → Create Credentials → OAuth client ID**
2. **Application type:** Web application
3. **Name:** `Kerdos Web`
4. **Authorized redirect URIs:** Agrega esta URL EXACTA:
   ```
   https://bdistkrcwwfxcxubsyfl.supabase.co/auth/v1/callback
   ```
5. **Authorized JavaScript origins:**
   ```
   https://bdistkrcwwfxcxubsyfl.supabase.co
   ```
6. Toca **Create**
7. **Copia el Client ID** que aparece (lo necesitas en el Paso 4)

### 3.2 Android Client ID (para la app)

1. **Create Credentials → OAuth client ID**
2. **Application type:** Android
3. **Name:** `Kerdos Android`
4. **Package name:** `com.kerdos.kerdos`
5. **SHA-1 certificate fingerprint:**
   ```
   C5:56:1C:CA:8A:B9:70:B6:AA:59:7A:E2:8E:C8:49:6F:28:A3:A3:C1
   ```
6. Toca **Create**
7. **Copia el Client ID** (opcional, a veces se necesita en pruebas)

> ⚠️ **Para release (Play Store):** Cuando firmes tu APK con el keystore de release, genera su SHA-1 con:
> ```bash
> keytool -list -v -keystore /ruta/a/tu-release.keystore -alias tu-alias
> ```
> Y agrega ese SHA-1 como otro Android client ID.

---

## Paso 4: Configurar Supabase Auth

1. Ve a **Supabase Dashboard → Authentication → Providers**
2. Selecciona **Google**
3. **Habilita** el provider (toggle)
4. Pega el **Web Client ID** del Paso 3.1
5. Client Secret: déjalo vacío (no se necesita para Google Sign-In con Supabase)
6. **Save**

---

## Paso 5: Actualizar Android Config

Ya está configurado `android/app/build.gradle.kts` con `minSdk = flutter.minSdkVersion`.

Google Sign-In para Android requiere **Android 6.0 (API 23)** como mínimo. Flutter ya maneja esto.

El `AndroidManifest.xml` no necesita cambios para Google Sign-In. El plugin `google_sign_in` maneja la autenticación automáticamente.

---

## Paso 6: Probar

```bash
flutter run
```

1. La app arranca en Splash → Login
2. Toca "Continuar con Google"
3. Se abre el diálogo de Google para seleccionar cuenta
4. Seleccionas tu cuenta
5. Eres redirigido al Dashboard

---

## Troubleshooting

### "Developer Error" en el diálogo de Google
- Verifica que el SHA-1 en Google Cloud coincida EXACTAMENTE con el del keystore
- Verifica que el package name sea `com.kerdos.kerdos`

### "Invalid client_id" en Supabase
- Verifica que pegaste el **Web Client ID** (no el Android Client ID) en Supabase
- Verifica que la redirect URI en Google Cloud es exactamente:
  `https://bdistkrcwwfxcxubsyfl.supabase.co/auth/v1/callback`

### Error 12501 en Android
- Limpia el proyecto: `flutter clean && flutter pub get`
- Reinstala la app en el dispositivo (no solo hot reload)
