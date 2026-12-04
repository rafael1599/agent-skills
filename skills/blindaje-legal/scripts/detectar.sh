#!/usr/bin/env bash
# detectar.sh — Qué chequeos de blindaje-legal aplican a un proyecto.
# Uso: bash detectar.sh [RAIZ]   (por defecto, el directorio actual)
# Sólo lee archivos de código y config (no .md, no builds, no tests, no carpetas de agentes).
# Imprime por chequeo: APLICA / no detectado, y hasta MAX líneas que lo disparan.
# Patrones resumidos de references/*.md; si cambian allá, revisar acá.

set -u
ROOT="${1:-.}"
MAX="${MAX:-6}"
cd "$ROOT" || { echo "No existe $ROOT" >&2; exit 1; }

EXTS=(ts tsx js jsx mjs cjs vue svelte astro html htm css scss sass less php py rb go
      swift kt kts java dart erb liquid njk hbs ejs toml yaml yml plist xml)
SKIP_DIRS=(node_modules .git dist build out .next .nuxt .svelte-kit .output coverage vendor
           .turbo .vercel .netlify Pods playwright-report test-results .agent .agents .claude
           .cursor .github docs storybook-static test tests __tests__ mocks fixtures evals
           scripts reports)

if command -v rg >/dev/null 2>&1; then
  RG_ARGS=(--no-heading -n -i --max-columns 200 --max-columns-preview)
  for e in "${EXTS[@]}"; do RG_ARGS+=(-g "*.$e"); done
  for d in "${SKIP_DIRS[@]}"; do RG_ARGS+=(-g "!**/$d/**"); done
  RG_ARGS+=(-g '!*.min.*' -g '!*.map' -g '!*lock*' -g '!*.test.*' -g '!*.spec.*')
  hits() { rg "${RG_ARGS[@]}" -e "$1" . 2>/dev/null; }
  hits_with_pkg() { rg "${RG_ARGS[@]}" -g 'package.json' -g 'app.json' -e "$1" . 2>/dev/null; }
else
  GREP_ARGS=(-rIniE)
  for e in "${EXTS[@]}"; do GREP_ARGS+=(--include="*.$e"); done
  for d in "${SKIP_DIRS[@]}"; do GREP_ARGS+=(--exclude-dir="$d"); done
  GREP_ARGS+=(--exclude='*.min.*' --exclude='*.map' --exclude='*lock*' --exclude='*.test.*' --exclude='*.spec.*')
  hits() { grep "${GREP_ARGS[@]}" -e "$1" . 2>/dev/null | cut -c1-200; }
  hits_with_pkg() { grep "${GREP_ARGS[@]}" --include='package.json' --include='app.json' -e "$1" . 2>/dev/null | cut -c1-200; }
fi

FOUND_9B=0
FOUND_13=0

check_fn() {
  local fn="$1" id="$2" title="$3" pattern="$4" out n
  out="$("$fn" "$pattern")"
  if [ -n "$out" ]; then
    n=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
    printf '\n[%s] %s — APLICA (%s coincidencias)\n' "$id" "$title" "$n"
    printf '%s\n' "$out" | head -n "$MAX" | sed 's/^/    /'
    [ "$id" = "9b" ] && FOUND_9B=1
    [ "$id" = "13" ] && FOUND_13=1
  else
    printf '\n[%s] %s — no detectado\n' "$id" "$title"
  fi
}

check() { check_fn hits "$@"; }
check_pkg() { check_fn hits_with_pkg "$@"; }

echo "blindaje-legal · detección en $(pwd)"

check 0 "Registro público de usuarios (contexto para 1, 4, 9)" \
  "auth\.signUp|signUpWith|createUserWithEmail|['\"\`]/(signup|sign-up|register)['\"\`/?]"

check 1 "Edad en el registro (COPPA)" \
  'birth_?date|date_?of_?birth|\bdob\b|age_?gate|tagForChildDirectedTreatment|over_?13|min_?age|isAdult'

check 2 "Fuentes y CDNs de terceros" \
  'fonts\.googleapis\.com|fonts\.gstatic\.com|use\.typekit\.net|kit\.fontawesome\.com|use\.fontawesome\.com|unpkg\.com|cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com|ajax\.googleapis\.com|code\.jquery\.com|gravatar|youtube\.com/embed|youtu\.be|player\.vimeo\.com|maps\.googleapis\.com|google\.com/maps/embed|react-google-maps|google\.com/recaptcha|api\.web3forms\.com|formspree|getform\.io|basin\.'

check 3 "Grabación de sesiones" \
  'posthog|replayIntegration|replaysSessionSampleRate|logrocket|hotjar|clarity\.ms|@microsoft/clarity|fullstory|_fs_capture_on_startup|@openreplay|mouseflow|smartlook|inspectlet|luckyorange|contentsquare'

check 4 "Emails de marketing" \
  "from ['\"]resend['\"]|@sendgrid/mail|mailchimp|postmark|nodemailer|client-ses|mailgun|brevo|sib-api-v3|customerio|loops\.so|@react-email|(^|[^@])\bnewsletter\b|marketing_opt_in|List-Unsubscribe"

check 5 "Suscripciones / renovación automática" \
  "mode: *['\"]subscription|subscriptions\.(create|update)|trial_period_days|billingPortal|@paddle/|lemonsqueezy|chargebee|recurly|revenuecat|react-native-iap|StoreKit|cancel_at_period_end"

check 6 "Contenido subido por usuarios (DMCA)" \
  'multer|busboy|uploadthing|cloudinary|createSignedUploadUrl|storage\.from\(|PutObjectCommand|type=.file.'

check 7 "Cookies, consentimiento, CCPA/GPC" \
  'googletagmanager\.com|google-analytics\.com|react-ga4|@next/third-parties|@vercel/analytics|cloudflareinsights|plausible\.io|next-plausible|plausible-tracker|umami|mixpanel|amplitude|segment\.(com|io)|@segment/|localStorage\.setItem|gtag\(|GTM-|fbq\(|connect\.facebook\.net|ttq\.|snap\.licdn\.com|criteo|adroll|cookieconsent|cookiebot|onetrust|iubenda|klaro|globalPrivacyControl|sec-gpc|Do Not Sell|Your Privacy Choices|document\.cookie'

check 8 "Accesibilidad (overlays y bloqueos)" \
  'acsbapp|accessibe|userway|audioeye|equalweb|user-scalable *= *no|maximum-scale *= *1|onPaste=|outline: *(none|0)\b|outline-none'

check 9a "Política de privacidad y términos" \
  'privacy-?policy|/privacy|privacidad|terms-of-(service|use)|/terms|terminos|PrivacyInfo'

check 9b "Borrado de cuenta (apps en tiendas)" \
  'delete-?account|deleteUser|eliminar cuenta|deleteAccount'

check_pkg 9c "SDKs y proveedores que transmiten datos (privacidad y Data safety)" \
  '@react-native-firebase|firebase-admin|react-native-maps|places\.googleapis\.com|maps\.googleapis\.com|tile\.openstreetmap\.org|nominatim\.openstreetmap\.org|@sentry/|@opentelemetry/|logtail|betterstack|@anthropic-ai/sdk|api\.x\.ai|api\.openai\.com|api\.groq\.com|api\.elevenlabs\.io|@elevenlabs/|@livekit/|@stripe/|from ['"'"'"]stripe['"'"'"]'

check 10 "Reseñas y dark patterns" \
  'testimonial|aggregateRating|randomuser\.me|pravatar|rating: *5\b|countdown|(checked|defaultChecked).{0,80}(marketing|newsletter|consent|terms)'

check 11 "Perú (Ley 29733, Libro de Reclamaciones, IGV)" \
  "https?://[a-z0-9.-]+\\.pe\\b|\\bIGV\\b|[ >\"'(]S/ ?[0-9]+[.,]|wa\\.me/51|Lima, Per|libro de reclamaciones"

check 12a "Monitoreo de empleados (ponche / control de horas)" \
  'clock_?(in|out)|ponch[ae]|time_?entr|timesheet|geofence|geocerca'

check_pkg 12b "Ubicación en segundo plano (apps móviles / flotas)" \
  'ACCESS_BACKGROUND_LOCATION|NSLocationAlways|startLocationUpdatesAsync|requestBackgroundPermissionsAsync|isAndroidBackgroundLocationEnabled|BackgroundGeolocation|expo-location|watchPosition'

check_pkg 13 "Mensajería por WhatsApp y SMS (baja por chat)" \
  '@whiskeysockets/baileys|whatsapp-web\.js|graph\.facebook\.com/v[0-9.]+/[^/]+/messages|\btwilio\b|@vonage/|messagebird|socket\.sendMessage'

echo
echo "Señales de plataforma:"
FIND_PRUNE=()
for d in "${SKIP_DIRS[@]}"; do
  [ "${#FIND_PRUNE[@]}" -gt 0 ] && FIND_PRUNE+=(-o)
  FIND_PRUNE+=(-name "$d")
done

FOUND_MOBILE=0
while IFS= read -r m; do
  [ -n "$m" ] || continue
  echo "    app móvil: $m"
  FOUND_MOBILE=1
done < <(find . -maxdepth 3 \( "${FIND_PRUNE[@]}" \) -prune -o \
  \( -name ios -o -name android -o -name app.json -o -name app.config.ts -o -name app.config.js \
     -o -name capacitor.config.ts -o -name capacitor.config.json -o -name pubspec.yaml \) -print 2>/dev/null | sort)

PKG_FILES=()
while IFS= read -r p; do
  [ -n "$p" ] && PKG_FILES+=("$p")
done < <(find . -maxdepth 3 \( "${FIND_PRUNE[@]}" \) -prune -o -type f -name package.json -print 2>/dev/null | sort)

if [ "${#PKG_FILES[@]}" -gt 0 ]; then
  grep -hoE '"(next|vite|react|react-native|vue|svelte|astro|nuxt|@sveltejs/kit|expo)"' "${PKG_FILES[@]}" 2>/dev/null \
    | sort -u | sed 's/^/    stack: /'
fi

echo
echo "«no detectado» en 9a con datos personales (0, 4, 7, 13, <form>) = falta la política."
[ "$FOUND_MOBILE" -eq 1 ] && [ "$FOUND_9B" -eq 0 ] && echo "Aviso: app móvil detectada sin borrado de cuenta (9b); revisar requisito de tiendas y Data safety."
[ "$FOUND_13" -eq 1 ] && echo "Aviso: mensajería por WhatsApp/SMS detectada (13); comprobar lista de supresión en el embudo de salida."
echo "Descartar countdowns que no son ofertas y ejemplos en prompts. Leer lo señalado antes de concluir."
