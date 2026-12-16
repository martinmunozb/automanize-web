(() => {
  const modal = document.getElementById('cta-modal');
  const card = modal.querySelector('.modal-card');
  const screens = [...modal.querySelectorAll('.modal-screen')];
  const backButton = modal.querySelector('.modal-back');
  const closeXButton = modal.querySelector('.modal-close');
  const openButtons = document.querySelectorAll('.js-open-cta');
  const closeButtons = document.querySelectorAll('.js-close-cta');
  const gotoButtons = modal.querySelectorAll('[data-goto]');
  let lastFocus = null;
  let screenHistory = [];
  let blockClose = false;

  const SUPABASE_URL = 'https://edjugpekcntzvqaskbmc.supabase.co';
  const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVkanVncGVrY250enZxYXNrYm1jIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIxMTc0NjksImV4cCI6MjA4NzY5MzQ2OX0.JOyutVcE_OB5Bszuz12_aTBK4RRzD-a79QQ3uLS7IyA';

  // Funnel propio en Supabase (landing_eventos): un id de sesion por visitante,
  // guardado en localStorage, para poder ver despues por SQL cuantos abren el popup,
  // a que pantalla llegan y donde abandonan. Solo inserta, nunca lee.
  // crypto.randomUUID no existe en iOS < 15.4 ni en algunos navegadores internos
  // (Instagram/Facebook), y localStorage puede lanzar error: sin este fallback el
  // script entero se rompia y esa visita ni se registraba ni podia abrir el popup.
  const newId = () => (typeof crypto !== 'undefined' && crypto.randomUUID)
    ? crypto.randomUUID()
    : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, c => {
        const r = Math.random() * 16 | 0;
        return (c === 'x' ? r : (r & 3) | 8).toString(16);
      });
  let sessionId = null;
  try { sessionId = localStorage.getItem('nize-landing-session'); } catch (e) {}
  if (!sessionId) {
    sessionId = newId();
    try { localStorage.setItem('nize-landing-session', sessionId); } catch (e) {}
  }
  const logEvento = (evento, pantalla, meta) => {
    window.nizeFetchDatos(`${SUPABASE_URL}/rest/v1/landing_eventos`, {
      method: 'POST',
      keepalive: true,
      headers: {
        'Content-Type': 'application/json',
        apikey: SUPABASE_ANON_KEY,
        Authorization: `Bearer ${SUPABASE_ANON_KEY}`,
        Prefer: 'return=minimal',
      },
      body: JSON.stringify({ session_id: sessionId, evento, pantalla, meta }),
    }).catch(() => {});
  };
  // De donde viene la visita: sin esto no se distingue el trafico de anuncios del resto.
  const qs = new URLSearchParams(window.location.search);
  logEvento('page_view', undefined, {
    referrer: document.referrer || null,
    utm_source: qs.get('utm_source'),
    utm_campaign: qs.get('utm_campaign'),
    utm_content: qs.get('utm_content'),
    fbclid: qs.has('fbclid'),
  });

  // El paso de WhatsApp es obligatorio: sin X, sin atras, sin cerrar por fuera/Esc.
  const BLOCKING_SCREENS = new Set(['whatsapp']);

  const focusables = () => [...modal.querySelectorAll('button, a[href], input, textarea')]
    .filter(el => !el.disabled && el.offsetParent !== null);

  const showScreen = (name, canGoBack) => {
    screens.forEach(screen => { screen.hidden = screen.dataset.screen !== name; });
    blockClose = BLOCKING_SCREENS.has(name);
    backButton.hidden = blockClose || !canGoBack;
    closeXButton.hidden = blockClose;
    card.scrollTop = 0;
    logEvento('screen_view', name);
  };

  const openModal = (startScreen) => {
    lastFocus = document.activeElement;
    screenHistory = [];
    showScreen(startScreen || 'elite-1', false);
    modal.classList.add('is-open');
    modal.setAttribute('aria-hidden', 'false');
    document.body.classList.add('modal-open');
    window.setTimeout(() => modal.querySelector('.modal-close')?.focus({ preventScroll: true }), 120);
  };

  const closeModal = () => {
    if (blockClose) return;
    modal.classList.remove('is-open');
    modal.setAttribute('aria-hidden', 'true');
    document.body.classList.remove('modal-open');
    lastFocus?.focus();
    logEvento('modal_close');
  };

  const goToScreen = (name) => {
    const current = screens.find(screen => !screen.hidden)?.dataset.screen;
    if (current) screenHistory.push(current);
    showScreen(name, true);
  };

  const goBack = () => {
    const previous = screenHistory.pop();
    showScreen(previous || 'elite-1', screenHistory.length > 0);
  };

  // Envia un evento al Pixel de Meta si el script cargo (puede fallar por bloqueadores).
  // El eventId, cuando se pasa, tiene que coincidir con el que se manda por Conversions
  // API (server-side) del mismo evento, para que Meta deduplique en vez de contar doble.
  const trackPixel = (event, params, eventId) => {
    if (typeof fbq !== 'function') return;
    fbq('track', event, params, eventId ? { eventID: eventId } : undefined);
  };

  // Reenvio server-side a la Conversions API (funcion meta-capi): no bloqueante,
  // si falla no afecta al flujo del usuario.
  const META_CAPI_URL = `${SUPABASE_URL}/functions/v1/meta-capi`;
  const sendCapiEvent = (eventName, { eventId, email, phone, contentName } = {}) => {
    // keepalive: el boton de WhatsApp navega a gracias.html justo despues de este
    // fetch — sin esto, el navegador corta la peticion a medias al desmontar la
    // pagina y el evento nunca llega completo al servidor (solo el preflight OPTIONS).
    fetch(META_CAPI_URL, {
      method: 'POST',
      keepalive: true,
      headers: { 'Content-Type': 'application/json', apikey: SUPABASE_ANON_KEY },
      body: JSON.stringify({
        event_name: eventName,
        event_id: eventId,
        event_source_url: window.location.href,
        email,
        phone,
        content_name: contentName,
        ...(window.AutomanizeMeta ? window.AutomanizeMeta.ids() : {}),
      }),
    }).catch(() => {});
  };

  openButtons.forEach(button => button.addEventListener('click', () => openModal(button.dataset.goto)));
  closeButtons.forEach(button => button.addEventListener('click', closeModal));
  gotoButtons.forEach(button => button.addEventListener('click', () => goToScreen(button.dataset.goto)));
  backButton.addEventListener('click', goBack);

  document.addEventListener('keydown', event => {
    if (!modal.classList.contains('is-open')) return;
    if (event.key === 'Escape') closeModal();
    if (event.key === 'Tab') {
      const items = focusables();
      const first = items[0];
      const last = items[items.length - 1];
      if (!first || !last) return;
      if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last.focus(); }
      else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first.focus(); }
    }
  });

  // --- Flujo Elite Gold: datos -> situacion -> agenda en Cal.com -> WhatsApp ---
  let eliteData = {};

  document.getElementById('eliteForm1')?.addEventListener('submit', (event) => {
    event.preventDefault();
    if (!event.target.checkValidity()) { event.target.reportValidity(); return; }
    eliteData = { ...eliteData, ...Object.fromEntries(new FormData(event.target).entries()) };
    goToScreen('elite-2');
  });

  document.getElementById('eliteForm2')?.addEventListener('submit', (event) => {
    event.preventDefault();
    if (!event.target.checkValidity()) { event.target.reportValidity(); return; }
    eliteData = { ...eliteData, ...Object.fromEntries(new FormData(event.target).entries()) };

    // El telefono tambien va en las notas, por si el tipo de evento las recoge:
    // calcom-booking lo saca de ahi si no llega en el campo propio de Cal.com.
    // Si se cambia el formato de esta linea, hay que cambiar la regex de alli.
    const notas = `Teléfono: ${eliteData.telefono || '—'} · Habitaciones/inmuebles: ${eliteData.volumen}. Mayor problema ahora: ${eliteData.problema}`;
    const params = new URLSearchParams({ name: eliteData.nombre || '', email: eliteData.email || '', notes: notas });
    // Cal.com pide el teléfono: se rellena solo para no preguntarlo otra vez. Exige
    // formato internacional; si no lo cumple, lo escribe la persona en el calendario.
    const telefonoCal = String(eliteData.telefono || '').replace(/[\s().-]/g, '').replace(/^00/, '+');
    if (/^[6789]\d{8}$/.test(telefonoCal)) params.set('attendeePhoneNumber', `+34${telefonoCal}`);
    else if (/^\+\d{8,15}$/.test(telefonoCal)) params.set('attendeePhoneNumber', telefonoCal);
    // El evento Schedule ya no sale de aqui (esto es solo abrir el calendario, no
    // reservar): lo manda calcom-booking cuando Cal.com confirma la reserva de
    // verdad. Para que Meta pueda atribuirlo al anuncio, viajan con la reserva
    // como metadata (vuelven en el webhook) el navegador y el clic del anuncio.
    const ids = window.AutomanizeMeta ? window.AutomanizeMeta.ids() : {};
    if (ids.fbp) params.set('metadata[fbp]', ids.fbp);
    if (ids.fbc) params.set('metadata[fbc]', ids.fbc);
    params.set('metadata[ua]', navigator.userAgent.slice(0, 400));
    params.set('metadata[url]', window.location.href.slice(0, 400));
    document.getElementById('calcomFrame').src = `https://cal.com/automanize/elitegold?${params.toString()}`;
    goToScreen('elite-calcom');
  });

  document.getElementById('joinWhatsapp')?.addEventListener('click', () => {
    const eventId = newId();
    trackPixel('Contact', { content_name: 'Comunidad de WhatsApp' }, eventId);
    sendCapiEvent('Contact', { eventId, email: eliteData.email, phone: eliteData.telefono, contentName: 'Comunidad de WhatsApp' });
    // Abre WhatsApp en pestaña nueva (ahi se queda el usuario) y deja que el enlace
    // navegue la pestaña actual a gracias.html por detras (href="gracias.html" en el HTML).
    window.open('https://chat.whatsapp.com/E0etJCg5X1e0kjdjfHkFhX', '_blank', 'noopener,noreferrer');
  });

  const observer = new IntersectionObserver(entries => {
    entries.forEach(entry => entry.isIntersecting && entry.target.classList.add('in-view'));
  }, { threshold: .14 });
  document.querySelectorAll('.reveal-on-scroll').forEach(element => observer.observe(element));

  // ── Video de producto del hero ──────────────────────────────────────────
  // Arranca solo al entrar en pantalla y se pausa al salir: un video grande
  // reproduciendose fuera de vista gasta bateria y datos para nada.
  //
  // El autoplay solo lo permite el navegador si va en silencio, asi que el
  // video arranca mudo y se ofrece un boton para activar el sonido. Si el
  // fichero no trae pista de audio, el boton no llega a aparecer.
  const videoHero = document.querySelector('[data-hero-video]');
  if (videoHero) {
    const botonSonido = document.querySelector('[data-video-sound]');
    const sinMovimiento = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    // En cuanto la persona toca play/pausa a mano, el video deja de
    // arrancarse/pararse solo al entrar o salir de pantalla: forzarlo tras un
    // clic explicito deshacia la eleccion nada mas hacer scroll un pelo.
    let pausadoPorUsuario = false;

    if (sinMovimiento) {
      // Con "reducir movimiento" activado no se reproduce nada solo: se deja
      // el poster quieto y el boton de play (de abajo) para quien quiera
      // lanzarlo.
      videoHero.removeAttribute('autoplay');
    } else {
      const visorVideo = new IntersectionObserver(entradas => {
        entradas.forEach(entrada => {
          if (pausadoPorUsuario) return;
          if (entrada.isIntersecting) {
            // play() devuelve una promesa que el navegador rechaza si decide
            // bloquear el autoplay. Sin el catch queda un error suelto en
            // consola; el boton de play sigue ahi para arrancarlo a mano.
            videoHero.play().catch(() => {});
          } else if (!videoHero.paused) {
            videoHero.pause();
          }
        });
      }, { threshold: .25 });
      visorVideo.observe(videoHero);
    }

    // ── Play/pausa ──────────────────────────────────────────────────────
    const botonPlay = document.querySelector('[data-video-play]');
    if (botonPlay) {
      const iconoPlay = botonPlay.querySelector('[data-video-play-icon]');
      const sincronizarIcono = () => {
        const enPausa = videoHero.paused;
        if (iconoPlay) iconoPlay.textContent = enPausa ? '▶' : '⏸';
        botonPlay.setAttribute('aria-label', enPausa ? 'Reproducir el vídeo' : 'Pausar el vídeo');
      };
      // Vinculado a los eventos reales del video, no solo al clic: asi
      // tambien se actualiza cuando el IntersectionObserver de arriba lo
      // arranca o para solo, o si el autoplay inicial falla.
      videoHero.addEventListener('play', sincronizarIcono);
      videoHero.addEventListener('pause', sincronizarIcono);
      sincronizarIcono();

      botonPlay.addEventListener('click', () => {
        pausadoPorUsuario = true;
        if (videoHero.paused) videoHero.play().catch(() => {});
        else videoHero.pause();
      });
    }

    // ── Velocidad ───────────────────────────────────────────────────────
    const botonVelocidad = document.querySelector('[data-video-speed]');
    if (botonVelocidad) {
      const VELOCIDADES = [1, 1.5, 2];
      let indiceVelocidad = 0;

      botonVelocidad.addEventListener('click', () => {
        indiceVelocidad = (indiceVelocidad + 1) % VELOCIDADES.length;
        videoHero.playbackRate = VELOCIDADES[indiceVelocidad];
        botonVelocidad.textContent = `${VELOCIDADES[indiceVelocidad]}×`;
      });
    }

    // ── Pantalla completa ───────────────────────────────────────────────
    // Sobre video-shell (el contenedor), no sobre el <video> suelto: asi la
    // barra de controles sigue encima y visible tambien a pantalla completa.
    const botonPantallaCompleta = document.querySelector('[data-video-fullscreen]');
    const contenedorVideo = document.querySelector('[data-video-shell]');
    if (botonPantallaCompleta && contenedorVideo) {
      const iconoPantallaCompleta = botonPantallaCompleta.querySelector('[data-video-fullscreen-icon]');
      const sincronizarPantallaCompleta = () => {
        const activa = document.fullscreenElement === contenedorVideo;
        if (iconoPantallaCompleta) iconoPantallaCompleta.textContent = activa ? '⤡' : '⛶';
        botonPantallaCompleta.setAttribute('aria-label', activa ? 'Salir de pantalla completa' : 'Ver a pantalla completa');
      };
      document.addEventListener('fullscreenchange', sincronizarPantallaCompleta);

      botonPantallaCompleta.addEventListener('click', () => {
        if (document.fullscreenElement) document.exitFullscreen();
        else contenedorVideo.requestFullscreen?.().catch(() => {});
      });
    }

    // El boton de sonido solo tiene sentido si el video trae audio. No hay una
    // forma estandar de saberlo, asi que se prueban las propiedades que exponen
    // los distintos navegadores; si ninguna responde se asume que si lo tiene
    // (mejor un boton de mas que un video mudo sin manera de activarlo).
    const tieneAudio = video => {
      if (typeof video.mozHasAudio === 'boolean') return video.mozHasAudio;
      if (typeof video.webkitAudioDecodedByteCount === 'number') return video.webkitAudioDecodedByteCount > 0;
      if (video.audioTracks) return video.audioTracks.length > 0;
      return true;
    };

    if (botonSonido) {
      videoHero.addEventListener('loadeddata', () => {
        if (tieneAudio(videoHero)) botonSonido.hidden = false;
      }, { once: true });

      botonSonido.addEventListener('click', () => {
        videoHero.muted = !videoHero.muted;
        const icono = botonSonido.querySelector('.video-sound-icon');
        const texto = botonSonido.querySelector('.video-sound-text');
        if (icono) icono.textContent = videoHero.muted ? '\u{1F507}' : '\u{1F50A}';
        if (texto) texto.textContent = videoHero.muted ? 'Activar sonido' : 'Silenciar';
        botonSonido.setAttribute('aria-label', videoHero.muted ? 'Activar sonido' : 'Silenciar');
        // Al quitar el silencio puede haber quedado pausado por el bloqueo.
        if (!videoHero.muted && videoHero.paused) videoHero.play().catch(() => {});
      });
    }
  }
})();
