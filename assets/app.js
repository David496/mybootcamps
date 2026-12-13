(() => {
  'use strict';

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));
  const BASE_URL = new URL('./', document.baseURI);
  const REDUCED_MOTION = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  const STORAGE = {
    theme: 'mb:theme',
    progress: 'mb:progress',
    openBootcamps: 'mb:openBootcamps',
    openFolders: 'mb:openFolders',
    last: 'mb:last',
  };

  const ALERT_LABELS = {
    NOTE: 'Nota',
    TIP: 'Consejo',
    IMPORTANT: 'Importante',
    WARNING: 'Advertencia',
    CAUTION: 'Precaución',
  };

  const LANGUAGE_LABELS = {
    js: 'JavaScript',
    javascript: 'JavaScript',
    ts: 'TypeScript',
    typescript: 'TypeScript',
    jsx: 'JSX',
    tsx: 'TSX',
    py: 'Python',
    python: 'Python',
    sh: 'Shell',
    bash: 'Bash',
    shell: 'Shell',
    zsh: 'Shell',
    ps1: 'PowerShell',
    powershell: 'PowerShell',
    yml: 'YAML',
    yaml: 'YAML',
    json: 'JSON',
    html: 'HTML',
    css: 'CSS',
    scss: 'SCSS',
    sql: 'SQL',
    md: 'Markdown',
    markdown: 'Markdown',
    dockerfile: 'Dockerfile',
    docker: 'Dockerfile',
    go: 'Go',
    rust: 'Rust',
    java: 'Java',
    php: 'PHP',
    rb: 'Ruby',
    ruby: 'Ruby',
    cs: 'C#',
    csharp: 'C#',
    cpp: 'C++',
    c: 'C',
    diff: 'Diff',
    ini: 'INI',
    toml: 'TOML',
    text: 'Texto',
    txt: 'Texto',
    plaintext: 'Texto',
  };

  const state = {
    manifest: null,
    site: {},
    bootcamps: new Map(),
    fileMap: new Map(),
    flatBySlug: new Map(),
    route: null,
    routeToken: 0,
    progress: new Set(),
    openBootcamps: new Set(),
    openFolders: new Set(),
    last: null,
    searchIndex: null,
    searchPromise: null,
    searchFailed: false,
    searchSelected: -1,
    searchReturnFocus: null,
    drawerOpen: false,
    drawerReturnFocus: null,
    diagramReturnFocus: null,
    diagramNatural: { width: 0, height: 0 },
    diagramScale: 1,
    mermaid: null,
    mermaidInit: false,
  };

  const bodyLocks = new Set();
  let searchTimer = null;
  let scrollTicking = false;
  let diagramDrag = null;
  let diagramPinch = null;

  const el = {
    app: $('#app'),
    main: $('#main'),
    topbar: $('#topbar'),
    brandText: $('#brandText'),
    menuBtn: $('#menuBtn'),
    closeDrawerBtn: $('#closeDrawerBtn'),
    drawerOverlay: $('#drawerOverlay'),
    sidebar: $('#sidebar'),
    sidebarNav: $('#sidebarNav'),
    sidebarStats: $('#sidebarStats'),
    sidebarRepo: $('#sidebarRepo'),
    repoLink: $('#repoLink'),
    footerRepo: $('#footerRepo'),
    footerTitle: $('#footerTitle'),
    footerUpdated: $('#footerUpdated'),
    themeBtn: $('#themeBtn'),
    themeColor: $('#themeColor'),
    searchBtn: $('#searchBtn'),
    searchKbd: $('#searchKbd'),
    searchOverlay: $('#searchOverlay'),
    searchInput: $('#searchInput'),
    searchResults: $('#searchResults'),
    searchCloseBtn: $('#searchCloseBtn'),
    lightbox: $('#lightbox'),
    lightboxImg: $('#lightboxImg'),
    lightboxCaption: $('#lightboxCaption'),
    lightboxClose: $('#lightboxClose'),
    diagramViewer: $('#diagramViewer'),
    diagramTitle: $('#diagramTitle'),
    diagramCanvas: $('#diagramCanvas'),
    diagramStage: $('#diagramStage'),
    diagramZoomValue: $('#diagramZoomValue'),
    diagramClose: $('#diagramClose'),
    toTop: $('#toTop'),
    toastRegion: $('#toastRegion'),
    readingProgress: $('#readingProgress'),
  };

  init();

  async function init() {
    bindStaticEvents();
    applyTheme(currentTheme(), false);

    if (isMacPlatform()) el.searchKbd.textContent = '⌘ K';

    state.progress = readSet(STORAGE.progress);
    state.openBootcamps = readSet(STORAGE.openBootcamps);
    state.openFolders = readSet(STORAGE.openFolders);
    state.last = readStoredJson(STORAGE.last);

    el.app.innerHTML = loadingHtml('Cargando biblioteca…');

    try {
      const manifest = await fetchJson('manifest.json');
      state.manifest = manifest;
      state.site = manifest.site || {};

      buildMaps();

      const hadSavedOpenState = readStorage(STORAGE.openBootcamps) !== null;
      if (!hadSavedOpenState && state.last?.slug && state.bootcamps.has(state.last.slug)) {
        state.openBootcamps.add(state.last.slug);
      }

      applySite();
      renderSidebar();
      updateReadingProgress();
      onScroll();

      window.addEventListener('hashchange', handleRoute);
      window.addEventListener('scroll', onScroll, { passive: true });
      window.matchMedia('(min-width: 1024px)').addEventListener('change', (event) => {
        if (event.matches) closeDrawer(false);
      });

      await handleRoute();
    } catch (error) {
      console.error(error);
      renderManifestError(error);
    }
  }

  /* ------------------------------------------------------------------------
     Utilidades
     ------------------------------------------------------------------------ */

  function safeDecode(value) {
    try {
      return decodeURIComponent(value);
    } catch {
      return value;
    }
  }

  function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>"']/g, (character) => {
      if (character === '&') return '&amp;';
      if (character === '<') return '&lt;';
      if (character === '>') return '&gt;';
      if (character === '"') return '&quot;';
      return '&#39;';
    });
  }

  const escapeAttr = escapeHtml;

  function escapeRegExp(value) {
    return String(value).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  function normalizeSearch(value) {
    return String(value || '')
      .toLowerCase()
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '');
  }

  function icon(name, className = 'icon') {
    return `<svg class="${className}" aria-hidden="true"><use href="#i-${name}"></use></svg>`;
  }

  function plural(count, singular, pluralForm) {
    return `${count} ${count === 1 ? singular : pluralForm}`;
  }

  function formatMinutes(total) {
    const minutes = Math.max(0, Math.round(Number(total) || 0));
    if (minutes < 60) return `${minutes} min`;
    const hours = Math.floor(minutes / 60);
    const rest = minutes % 60;
    return rest ? `${hours} h ${rest} min` : `${hours} h`;
  }

  function formatHours(minutes) {
    const value = (Number(minutes) || 0) / 60;
    if (value < 1) return `${Math.round(Number(minutes) || 0)} min`;
    return `${new Intl.NumberFormat('es', { maximumFractionDigits: 1 }).format(value)} h`;
  }

  function formatDate(value) {
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return '';
    return new Intl.DateTimeFormat('es', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    }).format(date);
  }

  function isMacPlatform() {
    return /Mac|iPhone|iPad|iPod/i.test(navigator.platform || navigator.userAgent || '');
  }

  function loadingHtml(label = 'Cargando…') {
    return `<div class="loading-block"><span class="spinner" aria-hidden="true"></span><span>${escapeHtml(label)}</span></div>`;
  }

  function readStorage(key) {
    try {
      return window.localStorage.getItem(key);
    } catch {
      return null;
    }
  }

  function writeStorage(key, value) {
    try {
      window.localStorage.setItem(key, value);
      return true;
    } catch {
      return false;
    }
  }

  function readStoredJson(key) {
    const raw = readStorage(key);
    if (!raw) return null;
    try {
      return JSON.parse(raw);
    } catch {
      return null;
    }
  }

  function readSet(key) {
    const value = readStoredJson(key);
    return new Set(Array.isArray(value) ? value.filter((item) => typeof item === 'string') : []);
  }

  function persistSet(key, set) {
    writeStorage(key, JSON.stringify(Array.from(set)));
  }

  function lockBody(reason) {
    bodyLocks.add(reason);
    document.body.classList.add('is-locked');
  }

  function unlockBody(reason) {
    bodyLocks.delete(reason);
    if (!bodyLocks.size) document.body.classList.remove('is-locked');
  }

  async function fetchJson(file) {
    const response = await fetch(new URL(file, BASE_URL), { cache: 'no-cache' });
    if (!response.ok) throw new Error(`${file}: HTTP ${response.status}`);
    return response.json();
  }

  function setPageMeta(title, description) {
    const siteTitle = state.site?.title || 'MyBootcamps';
    document.title = title || siteTitle;
    const metaDescription = document.querySelector('meta[name="description"]');
    if (metaDescription && description) metaDescription.setAttribute('content', description);
    const ogTitle = document.querySelector('meta[property="og:title"]');
    if (ogTitle) ogTitle.setAttribute('content', document.title);
    const ogDescription = document.querySelector('meta[property="og:description"]');
    if (ogDescription && description) ogDescription.setAttribute('content', description);
  }

  function showToast(message, iconName = 'check') {
    const toast = document.createElement('div');
    toast.className = 'toast';
    toast.innerHTML = `${icon(iconName)}<span>${escapeHtml(message)}</span>`;
    el.toastRegion.appendChild(toast);
    window.setTimeout(() => {
      toast.classList.add('is-leaving');
      window.setTimeout(() => toast.remove(), 230);
    }, 2200);
  }

  async function copyText(value) {
    try {
      await navigator.clipboard.writeText(value);
      return true;
    } catch {
      try {
        const area = document.createElement('textarea');
        area.value = value;
        area.setAttribute('readonly', '');
        area.style.position = 'fixed';
        area.style.opacity = '0';
        document.body.appendChild(area);
        area.select();
        const copied = document.execCommand('copy');
        area.remove();
        return copied;
      } catch {
        return false;
      }
    }
  }

  /* ------------------------------------------------------------------------
     Tema y datos del sitio
     ------------------------------------------------------------------------ */

  function currentTheme() {
    return document.documentElement.dataset.theme === 'dark' ? 'dark' : 'light';
  }

  function applyTheme(theme, persist = true) {
    const nextTheme = theme === 'dark' ? 'dark' : 'light';
    document.documentElement.dataset.theme = nextTheme;
    if (persist) writeStorage(STORAGE.theme, nextTheme);
    if (el.themeBtn) {
      el.themeBtn.setAttribute(
        'aria-label',
        nextTheme === 'dark' ? 'Activar tema claro' : 'Activar tema oscuro',
      );
      el.themeBtn.title = nextTheme === 'dark' ? 'Tema claro' : 'Tema oscuro';
    }
    if (el.themeColor) {
      el.themeColor.setAttribute('content', nextTheme === 'dark' ? '#0a0a11' : '#f6f6fa');
    }
  }

  function toggleTheme() {
    applyTheme(currentTheme() === 'dark' ? 'light' : 'dark');
  }

  function buildMaps() {
    state.bootcamps.clear();
    state.fileMap.clear();
    state.flatBySlug.clear();

    for (const bootcamp of state.manifest.bootcamps || []) {
      state.bootcamps.set(bootcamp.slug, bootcamp);
      const files = flattenTree(bootcamp.tree || []);
      state.flatBySlug.set(bootcamp.slug, files);
      files.forEach((file, index) => {
        state.fileMap.set(`${bootcamp.slug}/${file.path}`, {
          bootcamp,
          file,
          index,
          total: files.length,
        });
      });
    }
  }

  function flattenTree(nodes) {
    const files = [];
    for (const node of nodes || []) {
      if (node.type === 'folder') files.push(...flattenTree(node.children));
      else if (node.type === 'file') files.push(node);
    }
    return files;
  }

  function applySite() {
    const site = state.site || {};
    const title = site.title?.trim() || 'MyBootcamps';

    if (el.brandText) el.brandText.textContent = title;
    if (el.footerTitle) el.footerTitle.textContent = title;
    if (el.footerUpdated) {
      el.footerUpdated.textContent = state.manifest?.generatedAt
        ? `Actualizado el ${formatDate(state.manifest.generatedAt)}`
        : '';
    }

    const description = site.description?.trim();
    if (description) {
      const meta = document.querySelector('meta[name="description"]');
      if (meta) meta.setAttribute('content', description);
    }

    for (const link of [el.repoLink, el.sidebarRepo, el.footerRepo]) {
      if (!link) continue;
      if (site.repo) {
        link.href = site.repo;
        link.hidden = false;
      } else {
        link.hidden = true;
      }
    }

    updateSidebarStats();
  }

  function updateSidebarStats() {
    if (!el.sidebarStats) return;
    const bootcamps = state.manifest?.bootcamps || [];
    if (!bootcamps.length) {
      el.sidebarStats.textContent = 'Aún no hay bootcamps';
      return;
    }
    const lessons = bootcamps.reduce((total, item) => total + (item.lessonCount || 0), 0);
    const minutes = bootcamps.reduce((total, item) => total + (item.minutes || 0), 0);
    el.sidebarStats.textContent = `${plural(bootcamps.length, 'bootcamp', 'bootcamps')} · ${plural(lessons, 'lección', 'lecciones')} · ${formatMinutes(minutes)}`;
  }

  /* ------------------------------------------------------------------------
     Eventos estáticos
     ------------------------------------------------------------------------ */

  function bindStaticEvents() {
    el.themeBtn?.addEventListener('click', toggleTheme);
    el.menuBtn?.addEventListener('click', openDrawer);
    el.closeDrawerBtn?.addEventListener('click', () => closeDrawer(true));
    el.drawerOverlay?.addEventListener('click', () => closeDrawer(true));
    el.searchBtn?.addEventListener('click', openSearch);
    el.searchCloseBtn?.addEventListener('click', () => closeSearch(true));

    el.searchOverlay?.addEventListener('click', (event) => {
      if (event.target.closest('[data-close-search]')) closeSearch(true);
    });

    el.searchInput?.addEventListener('input', onSearchInput);
    el.searchInput?.addEventListener('keydown', onSearchKeydown);

    el.searchResults?.addEventListener('click', (event) => {
      if (event.target.closest('a')) closeSearch(false);
    });

    el.searchResults?.addEventListener('mouseover', (event) => {
      const result = event.target.closest('[data-search-item]');
      if (!result) return;
      state.searchSelected = Number(result.dataset.searchItem);
      updateSearchSelection();
    });

    el.sidebarNav?.addEventListener('click', onSidebarClick);
    el.app?.addEventListener('click', onAppClick);

    el.lightboxClose?.addEventListener('click', () => closeLightbox(true));
    el.lightbox?.addEventListener('click', (event) => {
      if (event.target.closest('[data-close-lightbox]')) closeLightbox(true);
    });

    el.diagramClose?.addEventListener('click', () => closeDiagramViewer(true));
    el.diagramViewer?.addEventListener('click', (event) => {
      if (event.target.closest('[data-close-diagram]')) closeDiagramViewer(true);
      if (event.target.closest('[data-diagram-zoom-in]')) zoomDiagram(1.25);
      if (event.target.closest('[data-diagram-zoom-out]')) zoomDiagram(0.8);
      if (event.target.closest('[data-diagram-fit]')) fitDiagram();
    });
    el.diagramStage?.addEventListener('wheel', onDiagramWheel, { passive: false });
    el.diagramStage?.addEventListener('dblclick', onDiagramDoubleClick);
    el.diagramStage?.addEventListener('pointerdown', onDiagramPointerDown);
    el.diagramStage?.addEventListener('pointermove', onDiagramPointerMove);
    el.diagramStage?.addEventListener('pointerup', endDiagramDrag);
    el.diagramStage?.addEventListener('pointercancel', endDiagramDrag);
    el.diagramStage?.addEventListener('touchstart', onDiagramTouchStart, { passive: true });
    el.diagramStage?.addEventListener('touchmove', onDiagramTouchMove, { passive: false });
    el.diagramStage?.addEventListener('touchend', onDiagramTouchEnd);
    el.diagramStage?.addEventListener('touchcancel', onDiagramTouchEnd);

    el.toTop?.addEventListener('click', () => {
      window.scrollTo({ top: 0, behavior: REDUCED_MOTION ? 'auto' : 'smooth' });
    });

    document.querySelector('.skip-link')?.addEventListener('click', (event) => {
      event.preventDefault();
      el.main.focus({ preventScroll: true });
      el.main.scrollIntoView({ behavior: REDUCED_MOTION ? 'auto' : 'smooth', block: 'start' });
    });

    document.addEventListener('keydown', onGlobalKeydown);
  }

  /* ------------------------------------------------------------------------
     Cajón de navegación móvil
     ------------------------------------------------------------------------ */

  function openDrawer() {
    if (window.innerWidth >= 1024 || state.drawerOpen) return;
    state.drawerOpen = true;
    state.drawerReturnFocus = document.activeElement;
    document.body.classList.add('drawer-open');
    lockBody('drawer');
    el.menuBtn?.setAttribute('aria-expanded', 'true');
    window.setTimeout(() => {
      el.closeDrawerBtn?.focus({ preventScroll: true });
      scrollSidebarToActive();
    }, 60);
  }

  function closeDrawer(restoreFocus = true) {
    if (!state.drawerOpen) return;
    state.drawerOpen = false;
    document.body.classList.remove('drawer-open');
    unlockBody('drawer');
    el.menuBtn?.setAttribute('aria-expanded', 'false');
    if (restoreFocus) {
      const target = state.drawerReturnFocus || el.menuBtn;
      target?.focus?.({ preventScroll: true });
    }
  }

  /* ------------------------------------------------------------------------
     Sidebar
     ------------------------------------------------------------------------ */

  function renderSidebar({ scrollActive = false } = {}) {
    if (!el.sidebarNav) return;
    const scroller = el.sidebarNav;
    const oldScroll = scroller.scrollTop;
    const route = state.route || { name: 'home' };
    const bootcamps = state.manifest?.bootcamps || [];
    const homeActive = route.name === 'home';

    let html = `
      <a class="nav-home${homeActive ? ' is-active' : ''}" href="#/"${homeActive ? ' aria-current="page"' : ''}>
        ${icon('home')}<span>Inicio</span>
      </a>
      <div class="nav-label">Bootcamps</div>
      <div class="nav-bootcamps">
    `;

    if (!bootcamps.length) {
      html += '<p class="nav-empty">Aún no hay bootcamps en la biblioteca.</p>';
    }

    for (const bootcamp of bootcamps) {
      const open = state.openBootcamps.has(bootcamp.slug);
      const active = route.slug === bootcamp.slug;
      const color = safeColor(bootcamp.color);
      html += `
        <div class="nav-bc${open ? ' is-open' : ''}${active ? ' is-active' : ''}" data-bc="${escapeAttr(bootcamp.slug)}">
          <div class="nav-bc-head" style="--bc-color:${escapeAttr(color)}">
            <a class="nav-bc-link" href="${buildBootcampHash(bootcamp.slug)}" title="${escapeAttr(bootcamp.title)}"${active && route.name === 'bootcamp' ? ' aria-current="page"' : ''}>
              <span class="nav-bc-icon" aria-hidden="true">${escapeHtml(bootcamp.icon || '📘')}</span>
              <span class="nav-bc-name">${escapeHtml(bootcamp.title)}</span>
              <span class="nav-bc-count">${bootcamp.lessonCount || 0}</span>
            </a>
            <button class="nav-caret" type="button" data-toggle-bootcamp="${escapeAttr(bootcamp.slug)}" aria-expanded="${open}" aria-label="${open ? 'Contraer' : 'Expandir'} ${escapeAttr(bootcamp.title)}">
              ${icon('chevron-right')}
            </button>
          </div>
          <div class="nav-bc-tree"${open ? '' : ' hidden'}>
            ${renderTreeNodes(bootcamp, bootcamp.tree || [], route)}
          </div>
        </div>
      `;
    }

    html += '</div>';
    scroller.innerHTML = html;
    scroller.scrollTop = oldScroll;

    if (scrollActive) {
      window.requestAnimationFrame(scrollSidebarToActive);
    }
  }

  function renderTreeNodes(bootcamp, nodes, route) {
    let html = '';
    for (const node of nodes || []) {
      if (node.type === 'folder') {
        const key = `${bootcamp.slug}/${node.path}`;
        const open = state.openFolders.has(key);
        html += `
          <div class="tree-folder${open ? ' is-open' : ''}">
            <button class="tree-row" type="button" data-toggle-folder="${escapeAttr(key)}" aria-expanded="${open}" title="${escapeAttr(node.name)}">
              ${icon('chevron-right', 'icon tree-chevron')}
              ${icon('folder', 'icon icon-folder')}
              <span>${escapeHtml(node.name)}</span>
            </button>
            <div class="tree-children"${open ? '' : ' hidden'}>
              ${renderTreeNodes(bootcamp, node.children || [], route)}
            </div>
          </div>
        `;
        continue;
      }

      const key = `${bootcamp.slug}/${node.path}`;
      const done = state.progress.has(key);
      const active =
        route.name === 'doc' && route.slug === bootcamp.slug && route.path === node.path;

      html += `
        <a class="tree-file${active ? ' is-active' : ''}${done ? ' is-done' : ''}" href="${buildDocHash(bootcamp.slug, node.path)}" title="${escapeAttr(node.title)}"${active ? ' aria-current="page"' : ''}>
          <span class="tree-file-title">${escapeHtml(node.title)}</span>
          <span class="tree-file-state" aria-label="${done ? 'Completada' : 'Pendiente'}">${icon('check')}</span>
        </a>
      `;
    }
    return html;
  }

  function onSidebarClick(event) {
    const bootcampToggle = event.target.closest('[data-toggle-bootcamp]');
    if (bootcampToggle) {
      const slug = bootcampToggle.dataset.toggleBootcamp;
      const group = bootcampToggle.closest('.nav-bc');
      const tree = group?.querySelector('.nav-bc-tree');
      const open = !state.openBootcamps.has(slug);
      if (open) state.openBootcamps.add(slug);
      else state.openBootcamps.delete(slug);
      group?.classList.toggle('is-open', open);
      if (tree) tree.hidden = !open;
      bootcampToggle.setAttribute('aria-expanded', String(open));
      bootcampToggle.setAttribute(
        'aria-label',
        `${open ? 'Contraer' : 'Expandir'} ${group?.querySelector('.nav-bc-name')?.textContent || 'bootcamp'}`,
      );
      persistSet(STORAGE.openBootcamps, state.openBootcamps);
      return;
    }

    const folderToggle = event.target.closest('[data-toggle-folder]');
    if (folderToggle) {
      const key = folderToggle.dataset.toggleFolder;
      const folder = folderToggle.closest('.tree-folder');
      const children = folder?.querySelector('.tree-children');
      const open = !state.openFolders.has(key);
      if (open) state.openFolders.add(key);
      else state.openFolders.delete(key);
      folder?.classList.toggle('is-open', open);
      if (children) children.hidden = !open;
      folderToggle.setAttribute('aria-expanded', String(open));
      persistSet(STORAGE.openFolders, state.openFolders);
      return;
    }

    if (event.target.closest('a') && state.drawerOpen) {
      closeDrawer(false);
    }
  }

  function scrollSidebarToActive() {
    if (!el.sidebarNav) return;
    const active =
      el.sidebarNav.querySelector('.tree-file.is-active') ||
      el.sidebarNav.querySelector('.nav-bc.is-active .nav-bc-link') ||
      el.sidebarNav.querySelector('.nav-home.is-active');
    if (!active) return;

    const navRect = el.sidebarNav.getBoundingClientRect();
    const activeRect = active.getBoundingClientRect();
    if (activeRect.top < navRect.top + 6 || activeRect.bottom > navRect.bottom - 6) {
      el.sidebarNav.scrollTop +=
        activeRect.top - navRect.top - el.sidebarNav.clientHeight / 2 + activeRect.height / 2;
    }
  }

  /* ------------------------------------------------------------------------
     Rutas
     ------------------------------------------------------------------------ */

  function encodePath(path) {
    return String(path || '')
      .split('/')
      .map((segment) => encodeURIComponent(segment))
      .join('/');
  }

  function buildBootcampHash(slug) {
    return `#/b/${encodeURIComponent(slug)}`;
  }

  function buildDocHash(slug, path, anchor = '') {
    const suffix = anchor ? `#${encodeURIComponent(anchor)}` : '';
    return `#/b/${encodeURIComponent(slug)}/${encodePath(path)}${suffix}`;
  }

  function currentRouteHash() {
    const route = state.route;
    if (!route) return '#/';
    if (route.name === 'doc') return buildDocHash(route.slug, route.path);
    if (route.name === 'bootcamp') return buildBootcampHash(route.slug);
    return '#/';
  }

  function parseRoute() {
    let raw = String(location.hash || '').replace(/^#\/?/, '');
    if (!raw) return { name: 'home', anchor: '' };

    let anchor = '';
    const anchorIndex = raw.indexOf('#');
    if (anchorIndex >= 0) {
      anchor = safeDecode(raw.slice(anchorIndex + 1));
      raw = raw.slice(0, anchorIndex);
    }

    const parts = raw
      .split('/')
      .filter(Boolean)
      .map((part) => safeDecode(part));

    if (parts[0] === 'b' && parts[1]) {
      const slug = parts[1];
      const path = parts.slice(2).join('/');
      if (path) return { name: 'doc', slug, path, anchor };
      return { name: 'bootcamp', slug, anchor };
    }

    return { name: 'notfound', anchor };
  }

  async function handleRoute() {
    if (!state.manifest) return;

    const token = ++state.routeToken;
    const route = parseRoute();
    state.route = route;

    closeDrawer(false);
    if (!el.searchOverlay.hidden) closeSearch(false);
    closeDiagramViewer(false);

    window.scrollTo({ top: 0, left: 0, behavior: 'instant' });
    el.readingProgress.style.width = '0%';

    if (route.name === 'home') {
      setPageMeta(state.site.title || 'MyBootcamps', state.site.description || '');
      renderSidebar();
      renderHome();
      updateReadingProgress();
      onScroll();
      return;
    }

    if (route.name === 'notfound') {
      renderSidebar();
      renderNotFound('La dirección que buscas no existe o cambió de lugar.');
      return;
    }

    const bootcamp = state.bootcamps.get(route.slug);
    if (!bootcamp) {
      renderSidebar();
      renderNotFound('No encontramos ese bootcamp. Puede que se haya renombrado.');
      return;
    }

    ensureOpenForRoute(route);
    renderSidebar({ scrollActive: true });

    if (route.name === 'bootcamp') {
      setPageMeta(
        `${bootcamp.title} · ${state.site.title || 'MyBootcamps'}`,
        bootcamp.description,
      );
      await renderBootcamp(bootcamp, route, token);
      return;
    }

    const found = state.fileMap.get(`${bootcamp.slug}/${route.path}`);
    if (!found) {
      renderNotFound('No encontramos esa lección dentro del bootcamp.');
      return;
    }

    setPageMeta(
      `${found.file.title} · ${bootcamp.title} · ${state.site.title || 'MyBootcamps'}`,
      bootcamp.description,
    );
    await renderDoc(bootcamp, found, route, token);
  }

  function ensureOpenForRoute(route) {
    if (!route.slug) return;
    state.openBootcamps.add(route.slug);

    if (route.name === 'doc') {
      const folders = route.path.split('/').slice(0, -1);
      let accumulated = '';
      for (const folder of folders) {
        accumulated = accumulated ? `${accumulated}/${folder}` : folder;
        state.openFolders.add(`${route.slug}/${accumulated}`);
      }
    }

    persistSet(STORAGE.openBootcamps, state.openBootcamps);
    persistSet(STORAGE.openFolders, state.openFolders);
  }

  function safeColor(value) {
    return /^#[0-9a-f]{3,8}$/i.test(String(value || '')) ? value : 'var(--accent)';
  }

  function humanizeSegment(value) {
    return String(value)
      .replace(/^(\d+)[\s._-]+/, '')
      .replace(/[-_]+/g, ' ')
      .replace(/\s+/g, ' ')
      .trim()
      .replace(/^./, (character) => character.toUpperCase());
  }

  function folderLabelFor(path) {
    const parts = String(path || '').split('/').slice(0, -1);
    return parts.length ? parts.map(humanizeSegment).join(' / ') : 'General';
  }

  /* ------------------------------------------------------------------------
     Progreso y última visita
     ------------------------------------------------------------------------ */

  function progressFor(bootcamp) {
    const files = state.flatBySlug.get(bootcamp.slug) || [];
    const done = files.filter((file) =>
      state.progress.has(`${bootcamp.slug}/${file.path}`),
    ).length;
    return {
      total: files.length,
      done,
      percent: files.length ? Math.round((done / files.length) * 100) : 0,
    };
  }

  function getResume() {
    if (!state.last?.slug || !state.last?.path) return null;
    const found = state.fileMap.get(`${state.last.slug}/${state.last.path}`);
    if (!found) return null;
    return {
      href: buildDocHash(found.bootcamp.slug, found.file.path),
      title: found.file.title,
      bootcamp: found.bootcamp.title,
      minutes: found.file.minutes,
    };
  }

  /* ------------------------------------------------------------------------
     Inicio
     ------------------------------------------------------------------------ */

  function renderHome() {
    const bootcamps = state.manifest?.bootcamps || [];
    const totalLessons = bootcamps.reduce((total, item) => total + (item.lessonCount || 0), 0);
    const totalMinutes = bootcamps.reduce((total, item) => total + (item.minutes || 0), 0);
    const resume = getResume();
    const site = state.site || {};
    const tagline = site.tagline?.trim() || 'Biblioteca de aprendizaje';
    const description =
      site.description?.trim() ||
      'Tus bootcamps generados con IA, organizados en un solo lugar para aprender a tu ritmo.';

    const cards = bootcamps.map((bootcamp) => renderBootcampCard(bootcamp)).join('');
    const resumeHtml = resume
      ? `
        <a class="continue-card" href="${resume.href}">
          <span class="continue-icon">${icon('play')}</span>
          <span class="continue-body">
            <span class="continue-eyebrow">Continuar donde lo dejaste</span>
            <span class="continue-title">${escapeHtml(resume.title)}</span>
            <span class="continue-sub">${escapeHtml(resume.bootcamp)} · ${formatMinutes(resume.minutes)}</span>
          </span>
          ${icon('arrow-right')}
        </a>
      `
      : '';

    const emptyHtml = !bootcamps.length
      ? `
        <div class="empty-state">
          <span class="empty-icon">${icon('layers')}</span>
          <h2>La biblioteca está vacía</h2>
          <p>Copia una carpeta con archivos <code>.md</code> dentro de <code>bootcamps/</code> y ejecuta <code>npm run build</code>. El sitio aparecerá aquí automáticamente.</p>
        </div>
      `
      : '';

    el.app.innerHTML = `
      <section class="page home-page">
        <div class="hero">
          <div class="hero-content">
            <p class="eyebrow">${icon('sparkles')} ${escapeHtml(tagline)}</p>
            <h1>Tus bootcamps,<br><span class="grad">en un solo lugar.</span></h1>
            <p class="hero-lede">${escapeHtml(description)}</p>
            <button class="hero-search" type="button" data-open-search>
              ${icon('search')}
              <span>Buscar lecciones, temas o herramientas…</span>
              <kbd>${isMacPlatform() ? '⌘ K' : 'Ctrl K'}</kbd>
            </button>
            <div class="hero-stats">
              <div class="hero-stat"><strong>${bootcamps.length}</strong><span>bootcamps</span></div>
              <div class="hero-stat"><strong>${totalLessons}</strong><span>lecciones</span></div>
              <div class="hero-stat"><strong>${formatHours(totalMinutes)}</strong><span>de contenido</span></div>
            </div>
          </div>
        </div>

        ${resumeHtml}
        ${emptyHtml}

        ${
          bootcamps.length
            ? `
              <div class="section-head">
                <h2>Tus bootcamps</h2>
                <p>${plural(bootcamps.length, 'ruta disponible', 'rutas disponibles')}</p>
              </div>
              <div class="bootcamp-grid">${cards}</div>
            `
            : ''
        }
      </section>
    `;

    updateReadingProgress();
  }

  function renderBootcampCard(bootcamp) {
    const progress = progressFor(bootcamp);
    const tag = bootcamp.tags?.[0] || 'Bootcamp';
    const progressLabel =
      progress.percent === 100
        ? 'Completado'
        : progress.percent > 0
          ? `${progress.percent}%`
          : 'Sin comenzar';

    return `
      <a class="bc-card" href="${buildBootcampHash(bootcamp.slug)}" style="--bc-color:${escapeAttr(safeColor(bootcamp.color))}" aria-label="Abrir ${escapeAttr(bootcamp.title)}">
        <div class="bc-card-top">
          <span class="bc-card-icon" aria-hidden="true">${escapeHtml(bootcamp.icon || '📘')}</span>
          <span class="bc-tag">${escapeHtml(tag)}</span>
        </div>
        <h3>${escapeHtml(bootcamp.title)}</h3>
        <p class="bc-card-desc">${escapeHtml(bootcamp.description || '')}</p>
        <div class="bc-card-meta">
          <span>${icon('book')} ${plural(bootcamp.lessonCount || 0, 'lección', 'lecciones')}</span>
          <span>${icon('clock')} ${formatMinutes(bootcamp.minutes || 0)}</span>
        </div>
        <div class="bc-card-progress">
          <span class="progress-track"><span class="progress-fill" style="width:${progress.percent}%"></span></span>
          <span>${progressLabel}</span>
        </div>
      </a>
    `;
  }

  /* ------------------------------------------------------------------------
     Estados de error
     ------------------------------------------------------------------------ */

  function renderNotFound(message) {
    setPageMeta(`No encontrado · ${state.site.title || 'MyBootcamps'}`, '');
    el.app.innerHTML = `
      <section class="page page--narrow">
        <div class="error-state">
          <span class="error-icon">${icon('file')}</span>
          <h2>No encontramos esa página</h2>
          <p>${escapeHtml(message)}</p>
          <a class="btn btn-primary" href="#/">${icon('home')} Volver al inicio</a>
        </div>
      </section>
    `;
    updateReadingProgress();
    onScroll();
  }

  function renderManifestError(error) {
    setPageMeta(`No se pudo cargar · MyBootcamps`, '');
    el.app.innerHTML = `
      <section class="page page--narrow">
        <div class="error-state">
          <span class="error-icon">${icon('layers')}</span>
          <h2>No se pudo cargar la biblioteca</h2>
          <p>El archivo <code>manifest.json</code> no está disponible o no se pudo leer. En local, ejecuta <code>npm run build</code> y recarga. En GitHub Pages, revisa que el workflow <strong>Publicar en GitHub Pages</strong> haya terminado correctamente.</p>
          <button class="btn btn-primary" type="button" data-retry>${icon('sparkles')} Reintentar</button>
        </div>
      </section>
    `;
    if (el.sidebarStats) el.sidebarStats.textContent = 'Contenido no disponible';
    console.error('Error cargando manifest.json:', error);
  }

  /* ------------------------------------------------------------------------
     Vista de bootcamp
     ------------------------------------------------------------------------ */

  async function renderBootcamp(bootcamp, route, token) {
    const files = state.flatBySlug.get(bootcamp.slug) || [];
    const progress = progressFor(bootcamp);
    const firstPending =
      files.find((file) => !state.progress.has(`${bootcamp.slug}/${file.path}`)) || files[0];
    const ctaLabel =
      progress.percent === 100
        ? 'Repasar bootcamp'
        : progress.done > 0
          ? 'Continuar bootcamp'
          : 'Comenzar bootcamp';
    const cta =
      firstPending && progress.total
        ? `<a class="btn btn-primary" href="${buildDocHash(bootcamp.slug, firstPending.path)}">${icon(progress.done > 0 ? 'arrow-right' : 'play')} ${ctaLabel}</a>`
        : '';

    const tags = (bootcamp.tags || [])
      .map((tag) => `<span class="bc-tag-pill">${escapeHtml(tag)}</span>`)
      .join('');

    const lessons = files.length
      ? renderLessonGroups(bootcamp, bootcamp.tree || [])
      : '<p class="bc-readme-empty">Todavía no hay lecciones en este bootcamp.</p>';

    el.app.innerHTML = `
      <section class="page">
        <nav class="crumbs" aria-label="Migas de pan">
          <a href="#/">Inicio</a>
          <span class="crumb-sep">/</span>
          <span class="crumb-current">${escapeHtml(bootcamp.title)}</span>
        </nav>

        <header class="bc-hero" style="--bc-color:${escapeAttr(safeColor(bootcamp.color))}">
          <div class="bc-hero-main">
            <span class="bc-hero-icon" aria-hidden="true">${escapeHtml(bootcamp.icon || '📘')}</span>
            <div class="bc-hero-info">
              <p class="eyebrow">Bootcamp</p>
              <h1>${escapeHtml(bootcamp.title)}</h1>
              <p class="bc-hero-desc">${escapeHtml(bootcamp.description || '')}</p>
              ${tags ? `<div class="bc-tags">${tags}</div>` : ''}
            </div>
          </div>

          <div class="bc-hero-bottom">
            <div class="bc-stats">
              <div class="bc-stat"><strong>${bootcamp.lessonCount || 0}</strong><span>lecciones</span></div>
              <div class="bc-stat"><strong>${formatMinutes(bootcamp.minutes || 0)}</strong><span>de lectura</span></div>
              <div class="bc-stat"><strong>${progress.done}/${progress.total}</strong><span>completadas</span></div>
            </div>
            <div class="bc-progress-box">
              <div class="bc-progress-label"><strong>Tu progreso</strong><span>${progress.percent}%</span></div>
              <span class="progress-track"><span class="progress-fill" style="width:${progress.percent}%"></span></span>
            </div>
          </div>

          ${cta ? `<div class="bc-hero-cta">${cta}</div>` : ''}
        </header>

        <div class="bc-layout">
          <div class="bc-content">
            <div class="prose bc-readme" id="bcReadme">
              <div class="search-loading"><span class="spinner" aria-hidden="true"></span><span>Cargando presentación…</span></div>
            </div>
          </div>

          <aside class="bc-toc-card" aria-label="Contenido del bootcamp">
            <div class="bc-toc-head">
              <h2>Contenido</h2>
              <span>${plural(progress.total, 'lección', 'lecciones')}</span>
            </div>
            <div class="bc-lessons">${lessons}</div>
            <div class="bc-toc-foot">
              <div class="progress-label"><span>Progreso</span><span>${progress.done} de ${progress.total}</span></div>
              <span class="progress-track"><span class="progress-fill" style="width:${progress.percent}%"></span></span>
            </div>
          </aside>
        </div>
      </section>
    `;

    const readmeMount = $('#bcReadme');
    if (!bootcamp.readme) {
      if (readmeMount) {
        readmeMount.innerHTML =
          '<p class="bc-readme-empty">Este bootcamp todavía no incluye una presentación <code>README.md</code>. Puedes empezar directamente por las lecciones.</p>';
      }
    } else {
      try {
        const raw = await fetchMarkdown(bootcamp, bootcamp.readme);
        if (token !== state.routeToken || !readmeMount) return;
        await renderMarkdownInto(readmeMount, raw, {
          bootcamp,
          path: bootcamp.readme,
          stripTitle: true,
        });
        if (token !== state.routeToken) return;
        if (route.anchor) {
          window.requestAnimationFrame(() =>
            scrollToHeading(route.anchor, { smooth: false, updateHash: false }),
          );
        }
      } catch (error) {
        console.error(error);
        if (readmeMount) {
          readmeMount.innerHTML = `<p class="bc-readme-empty">No se pudo cargar la presentación de este bootcamp.</p>`;
        }
      }
    }

    updateReadingProgress();
    onScroll();
  }

  function renderLessonGroups(bootcamp, nodes) {
    let html = '';
    for (const node of nodes || []) {
      if (node.type === 'folder') {
        html += `
          <div class="lesson-group">
            <div class="lesson-group-label">${icon('folder')}<span>${escapeHtml(node.name)}</span></div>
            ${renderLessonGroups(bootcamp, node.children || [])}
          </div>
        `;
        continue;
      }

      const done = state.progress.has(`${bootcamp.slug}/${node.path}`);
      html += `
        <a class="lesson-item${done ? ' is-done' : ''}" href="${buildDocHash(bootcamp.slug, node.path)}">
          <span class="lesson-check">${icon('check')}</span>
          <span class="lesson-title">${escapeHtml(node.title)}</span>
          <span class="lesson-time">${node.minutes} min</span>
        </a>
      `;
    }
    return html;
  }

  /* ------------------------------------------------------------------------
     Lección
     ------------------------------------------------------------------------ */

  async function renderDoc(bootcamp, found, route, token) {
    const file = found.file;
    const key = `${bootcamp.slug}/${file.path}`;
    const done = state.progress.has(key);
    const files = state.flatBySlug.get(bootcamp.slug) || [];
    const previousFile = found.index > 0 ? files[found.index - 1] : null;
    const nextFile = found.index < files.length - 1 ? files[found.index + 1] : null;

    const previous = previousFile
      ? {
          href: buildDocHash(bootcamp.slug, previousFile.path),
          title: previousFile.title,
          sub: folderLabelFor(previousFile.path),
        }
      : {
          href: buildBootcampHash(bootcamp.slug),
          title: bootcamp.readme ? bootcamp.readmeTitle || 'Presentación' : 'Inicio del bootcamp',
          sub: bootcamp.title,
        };

    const next = nextFile
      ? {
          href: buildDocHash(bootcamp.slug, nextFile.path),
          title: nextFile.title,
          sub: folderLabelFor(nextFile.path),
        }
      : {
          href: buildBootcampHash(bootcamp.slug),
          title: 'Volver al bootcamp',
          sub: bootcamp.title,
        };

    const folderLabel = folderLabelFor(file.path);
    const folderCrumb =
      folderLabel !== 'General'
        ? `<span class="crumb-sep">/</span><span class="crumb-current">${escapeHtml(folderLabel)}</span>`
        : '';

    el.app.innerHTML = `
      <section class="page page--doc">
        <div class="doc">
          <nav class="crumbs" aria-label="Migas de pan">
            <a href="#/">Inicio</a>
            <span class="crumb-sep">/</span>
            <a href="${buildBootcampHash(bootcamp.slug)}">${escapeHtml(bootcamp.title)}</a>
            ${folderCrumb}
          </nav>

          <article>
            <header class="doc-head">
              <p class="doc-kicker">
                <span class="doc-kicker-icon" aria-hidden="true">${escapeHtml(bootcamp.icon || '📘')}</span>
                <a href="${buildBootcampHash(bootcamp.slug)}">${escapeHtml(bootcamp.title)}</a>
                <span class="crumb-sep">/</span>
                <span>${escapeHtml(folderLabel)}</span>
              </p>
              <h1>${escapeHtml(file.title)}</h1>
              <div class="doc-meta">
                <span>${icon('clock')} ${formatMinutes(file.minutes)} de lectura</span>
                <span>${icon('file')} ${plural(file.words || 0, 'palabra', 'palabras')}</span>
              </div>
              <div class="doc-actions">
                ${completeButtonHtml(key, done)}
                <button class="btn btn-soft btn-sm" type="button" data-copy-link>
                  ${icon('link')} Copiar enlace
                </button>
              </div>
            </header>

            <div id="docToc"></div>
            <div class="prose" id="docContent">
              ${loadingHtml('Cargando lección…')}
            </div>
          </article>

          <nav class="pager" aria-label="Navegación entre lecciones">
            <a class="pager-link is-prev" href="${previous.href}">
              ${icon('arrow-left')}
              <span class="pager-body">
                <span class="pager-label">Anterior</span>
                <span class="pager-title">${escapeHtml(previous.title)}</span>
                <span class="pager-sub">${escapeHtml(previous.sub)}</span>
              </span>
            </a>
            <a class="pager-link is-next" href="${next.href}">
              <span class="pager-body">
                <span class="pager-label">Siguiente</span>
                <span class="pager-title">${escapeHtml(next.title)}</span>
                <span class="pager-sub">${escapeHtml(next.sub)}</span>
              </span>
              ${icon('arrow-right')}
            </a>
          </nav>

          <div class="doc-back">
            <a href="${buildBootcampHash(bootcamp.slug)}">${icon('arrow-left')} Volver a ${escapeHtml(bootcamp.title)}</a>
          </div>
        </div>
      </section>
    `;

    state.last = { slug: bootcamp.slug, path: file.path, at: Date.now() };
    writeStorage(STORAGE.last, JSON.stringify(state.last));

    const contentMount = $('#docContent');
    try {
      const raw = await fetchMarkdown(bootcamp, file.path);
      if (token !== state.routeToken || !contentMount) return;

      const result = await renderMarkdownInto(contentMount, raw, {
        bootcamp,
        path: file.path,
        stripTitle: true,
      });
      if (token !== state.routeToken) return;

      const tocMount = $('#docToc');
      if (tocMount) tocMount.innerHTML = buildTocHtml(result.headings);

      if (route.anchor) {
        window.requestAnimationFrame(() =>
          scrollToHeading(route.anchor, { smooth: false, updateHash: false }),
        );
      }
    } catch (error) {
      console.error(error);
      if (contentMount) {
        contentMount.innerHTML = `
          <div class="error-state" style="min-height:30vh">
            <span class="error-icon">${icon('file')}</span>
            <h2>No se pudo cargar la lección</h2>
            <p>Revisa que el archivo siga existiendo y que el manifiesto esté actualizado. Si acabas de agregar contenido, ejecuta <code>npm run build</code>.</p>
            <button class="btn btn-primary" type="button" data-retry>${icon('sparkles')} Reintentar</button>
          </div>
        `;
      }
    }

    updateReadingProgress();
    onScroll();
  }

  function completeButtonHtml(key, done) {
    return `
      <button class="complete-btn${done ? ' is-done' : ''}" type="button" data-complete="${escapeAttr(key)}" aria-pressed="${done}">
        <span class="complete-check">${icon('check')}</span>
        <span class="complete-label">${done ? 'Completada' : 'Marcar como completada'}</span>
      </button>
    `;
  }

  async function fetchMarkdown(bootcamp, filePath) {
    const response = await fetch(contentAssetUrl(bootcamp, filePath), { cache: 'no-cache' });
    if (!response.ok) {
      throw new Error(`No se pudo cargar ${filePath} (HTTP ${response.status})`);
    }
    return response.text();
  }

  /* ------------------------------------------------------------------------
     Markdown
     ------------------------------------------------------------------------ */

  let mermaidCounter = 0;

  function contentAssetUrl(bootcamp, filePath) {
    const segments = ['bootcamps', bootcamp.dir || bootcamp.slug, ...String(filePath || '').split('/')];
    return new URL(segments.map((segment) => encodeURIComponent(segment)).join('/'), BASE_URL).href;
  }

  function stripRuntimeFrontmatter(raw) {
    const match = String(raw).match(/^---\r?\n[\s\S]*?\r?\n---(?:\r?\n|$)/);
    return match ? String(raw).slice(match[0].length) : String(raw);
  }

  function stripLeadingH1(markdown) {
    return String(markdown).replace(/^\s*#\s+[^\n]*(?:\r?\n|$)/, '');
  }

  async function renderMarkdownInto(container, raw, { bootcamp, path, stripTitle = true }) {
    if (!window.marked || typeof window.marked.parse !== 'function') {
      throw new Error('No se pudo cargar el renderizador de Markdown.');
    }

    const body = stripRuntimeFrontmatter(raw);
    const content = stripTitle ? stripLeadingH1(body) : body;
    let html = window.marked.parse(content, { gfm: true, breaks: false });

    if (window.DOMPurify) {
      html = window.DOMPurify.sanitize(html, {
        ADD_TAGS: ['iframe'],
        ADD_ATTR: [
          'target',
          'allowfullscreen',
          'frameborder',
          'loading',
          'allow',
          'referrerpolicy',
        ],
      });
    }

    container.innerHTML = html;
    transformCallouts(container);
    wrapTables(container);
    rewriteContentUrls(container, bootcamp, path);
    const headings = addHeadingAnchors(container);
    await renderMermaidDiagrams(container);
    styleCodeBlocks(container);
    prepareImages(container);

    return { headings };
  }

  function transformCallouts(container) {
    for (const blockquote of $$('blockquote', container)) {
      const firstParagraph = blockquote.querySelector('p');
      if (!firstParagraph) continue;

      const match = firstParagraph.textContent.match(
        /^\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*/i,
      );
      if (!match) continue;

      const type = match[1].toUpperCase();
      firstParagraph.innerHTML = firstParagraph.innerHTML.replace(
        /^\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*(?:<br\s*\/?>)?\s*/i,
        '',
      );

      if (!firstParagraph.textContent.trim() && !firstParagraph.querySelector('img')) {
        firstParagraph.remove();
      }

      blockquote.classList.add('callout', `callout-${type.toLowerCase()}`);
      blockquote.dataset.callout = ALERT_LABELS[type] || type;
    }
  }

  function wrapTables(container) {
    for (const table of $$('table', container)) {
      if (table.parentElement?.classList.contains('table-wrap')) continue;
      const wrapper = document.createElement('div');
      wrapper.className = 'table-wrap';
      table.parentNode.insertBefore(wrapper, table);
      wrapper.appendChild(table);
    }
  }

  function addHeadingAnchors(container) {
    const headings = [];
    const used = new Set();

    for (const heading of $$('h2, h3, h4', container)) {
      const text = heading.textContent.replace(/\s+/g, ' ').trim();
      if (!text) continue;

      const baseId = heading.id || slugifyHeading(text);
      let id = baseId;
      let suffix = 2;
      while (used.has(id)) {
        id = `${baseId}-${suffix}`;
        suffix += 1;
      }
      used.add(id);
      heading.id = id;

      const anchor = document.createElement('button');
      anchor.type = 'button';
      anchor.className = 'heading-anchor';
      anchor.dataset.headingAnchor = id;
      anchor.setAttribute('aria-label', `Copiar enlace a la sección: ${text}`);
      anchor.title = 'Copiar enlace a esta sección';
      anchor.textContent = '#';
      heading.prepend(anchor);

      if (heading.tagName === 'H2' || heading.tagName === 'H3') {
        headings.push({ id, text, level: Number(heading.tagName.slice(1)) });
      }
    }

    return headings;
  }

  function slugifyHeading(text) {
    return (
      normalizeSearch(text)
        .replace(/[^a-z0-9\s-]/g, '')
        .trim()
        .replace(/\s+/g, '-')
        .replace(/-+/g, '-')
        .slice(0, 90) || 'seccion'
    );
  }

  function styleCodeBlocks(container) {
    for (const pre of $$('pre', container)) {
      if (pre.closest('.code-shell')) continue;
      const code = pre.querySelector('code');
      if (!code) continue;

      const languageMatch = code.className.match(/(?:language|lang)-([\w+-]+)/i);
      const rawLanguage = languageMatch ? languageMatch[1].toLowerCase() : '';
      const label = rawLanguage
        ? LANGUAGE_LABELS[rawLanguage] || rawLanguage
        : 'Texto';

      if (window.hljs) {
        try {
          window.hljs.highlightElement(code);
        } catch {
          // Si el lenguaje no está disponible, el bloque se muestra sin resaltar.
        }
      }

      const shell = document.createElement('div');
      shell.className = 'code-shell';
      pre.parentNode.insertBefore(shell, pre);

      const header = document.createElement('div');
      header.className = 'code-head';
      header.innerHTML = `
        <span>${escapeHtml(label)}</span>
        <button class="code-copy" type="button" data-copy-code aria-label="Copiar código">
          ${icon('copy')}<span>Copiar</span>
        </button>
      `;

      shell.appendChild(header);
      shell.appendChild(pre);
    }
  }

  async function renderMermaidDiagrams(container) {
    const blocks = $$('pre > code.language-mermaid, pre > code.lang-mermaid', container);
    if (!blocks.length) return;

    const jobs = blocks.map((code) => {
      const source = code.textContent || '';
      const pre = code.closest('pre');
      const placeholder = document.createElement('div');
      placeholder.className = 'mermaid is-loading';
      placeholder.textContent = 'Cargando diagrama…';
      pre.replaceWith(placeholder);
      return { source, placeholder };
    });

    try {
      if (!state.mermaid) {
        const module = await import('https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs');
        state.mermaid = module.default || module;
      }
      if (!state.mermaidInit) {
        state.mermaid.initialize({
          startOnLoad: false,
          theme: 'dark',
          securityLevel: 'strict',
          fontFamily: 'Inter, ui-sans-serif, sans-serif',
        });
        state.mermaidInit = true;
      }

      for (const job of jobs) {
        if (!job.placeholder.isConnected) continue;
        try {
          mermaidCounter += 1;
          const result = await state.mermaid.render(
            `mb-mermaid-${Date.now()}-${mermaidCounter}`,
            job.source,
          );
          job.placeholder.classList.remove('is-loading');
          job.placeholder.innerHTML = result.svg;
          result.bindFunctions?.(job.placeholder);

          const openButton = document.createElement('button');
          openButton.type = 'button';
          openButton.className = 'mermaid-open';
          openButton.dataset.openDiagram = '';
          openButton.title = 'Ampliar diagrama';
          openButton.setAttribute('aria-label', 'Ampliar diagrama');
          openButton.innerHTML = `${icon('expand')}<span>Ampliar</span>`;
          job.placeholder.append(openButton);
        } catch (error) {
          console.warn('No se pudo renderizar un diagrama Mermaid:', error);
          job.placeholder.classList.remove('is-loading');
          job.placeholder.classList.add('is-error');
          job.placeholder.textContent = `No se pudo renderizar el diagrama.\n\n${job.source}`;
        }
      }
    } catch (error) {
      console.warn('No se pudo cargar Mermaid:', error);
      for (const job of jobs) {
        job.placeholder.classList.remove('is-loading');
        job.placeholder.classList.add('is-error');
        job.placeholder.textContent = `No se pudo cargar el visor de diagramas.\n\n${job.source}`;
      }
    }
  }

  function prepareImages(container) {
    for (const image of $$('img', container)) {
      image.setAttribute('loading', 'lazy');
      image.setAttribute('decoding', 'async');
      if (!image.getAttribute('alt')) image.setAttribute('alt', '');
    }
  }

  function splitHref(href) {
    let rest = String(href || '');
    let hash = '';
    let query = '';

    const hashIndex = rest.indexOf('#');
    if (hashIndex >= 0) {
      hash = rest.slice(hashIndex);
      rest = rest.slice(0, hashIndex);
    }

    const queryIndex = rest.indexOf('?');
    if (queryIndex >= 0) {
      query = rest.slice(queryIndex);
      rest = rest.slice(0, queryIndex);
    }

    return { path: rest, query, hash };
  }

  function resolveRelativePath(baseDirectory, target) {
    const stack = String(baseDirectory || '')
      .split('/')
      .filter(Boolean);

    for (const segment of String(target || '').split('/')) {
      if (!segment || segment === '.') continue;
      if (segment === '..') {
        if (stack.length) stack.pop();
        continue;
      }
      stack.push(segment);
    }

    return stack.join('/');
  }

  function rewriteContentUrls(container, bootcamp, filePath) {
    const baseDirectory = String(filePath || '').includes('/')
      ? String(filePath).slice(0, String(filePath).lastIndexOf('/') + 1)
      : '';

    for (const link of $$('a[href]', container)) {
      const href = link.getAttribute('href')?.trim();
      if (!href || href.startsWith('#')) continue;

      if (/^https?:\/\//i.test(href)) {
        link.target = '_blank';
        link.rel = 'noopener noreferrer';
        continue;
      }

      if (/^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(href) || href.startsWith('//')) {
        continue;
      }

      const parts = splitHref(href);
      if (!parts.path) continue;

      if (parts.path.startsWith('/')) {
        link.href = new URL(`${parts.path}${parts.query}${parts.hash}`, BASE_URL).href;
        link.target = '_blank';
        link.rel = 'noopener noreferrer';
        continue;
      }

      const resolved = resolveRelativePath(baseDirectory, safeDecode(parts.path));
      if (!resolved) continue;

      if (/\.(md|markdown)$/i.test(resolved)) {
        if (
          bootcamp.readme &&
          resolved.toLowerCase() === String(bootcamp.readme).toLowerCase()
        ) {
          const anchor = parts.hash
            ? `#${encodeURIComponent(safeDecode(parts.hash.slice(1)))}`
            : '';
          link.href = `${buildBootcampHash(bootcamp.slug)}${anchor}`;
        } else if (state.fileMap.has(`${bootcamp.slug}/${resolved}`)) {
          const anchor = parts.hash ? safeDecode(parts.hash.slice(1)) : '';
          link.href = buildDocHash(bootcamp.slug, resolved, anchor);
        } else {
          link.href = `${contentAssetUrl(bootcamp, resolved)}${parts.query}${parts.hash}`;
          link.target = '_blank';
          link.rel = 'noopener noreferrer';
        }
      } else {
        link.href = `${contentAssetUrl(bootcamp, resolved)}${parts.query}${parts.hash}`;
        link.target = '_blank';
        link.rel = 'noopener noreferrer';
      }
    }

    for (const image of $$('img[src]', container)) {
      const src = image.getAttribute('src')?.trim();
      if (!src || /^(?:data:|https?:|\/\/)/i.test(src) || /^[a-zA-Z][\w+.-]*:/.test(src)) {
        continue;
      }

      const parts = splitHref(src);
      if (!parts.path || parts.path.startsWith('/')) continue;
      const resolved = resolveRelativePath(baseDirectory, safeDecode(parts.path));
      if (!resolved) continue;

      image.src = `${contentAssetUrl(bootcamp, resolved)}${parts.query}`;
      image.removeAttribute('srcset');
    }
  }

  function buildTocHtml(headings) {
    if (!headings || headings.length < 2) return '';
    const open = window.matchMedia('(min-width: 900px)').matches ? ' open' : '';

    return `
      <details class="toc"${open}>
        <summary>
          ${icon('list')}
          <span>En esta página</span>
          <span class="toc-count">${headings.length}</span>
          ${icon('chevron-down', 'icon toc-chevron')}
        </summary>
        <nav class="toc-list" aria-label="Índice de la lección">
          ${headings
            .map(
              (heading) =>
                `<a href="#${escapeAttr(heading.id)}" class="${heading.level === 3 ? 'is-sub' : ''}">${escapeHtml(heading.text)}</a>`,
            )
            .join('')}
        </nav>
      </details>
    `;
  }

  function scrollToHeading(id, { smooth = true, updateHash = true } = {}) {
    const target = document.getElementById(id);
    if (!target) return false;

    const headerHeight =
      Number.parseFloat(
        getComputedStyle(document.documentElement).getPropertyValue('--header-h'),
      ) || 64;
    const top = window.scrollY + target.getBoundingClientRect().top - headerHeight - 18;

    window.scrollTo({
      top: Math.max(0, top),
      behavior: smooth && !REDUCED_MOTION ? 'smooth' : 'auto',
    });

    if (updateHash) {
      const base = location.href.split('#')[0];
      history.replaceState(null, '', `${base}${currentRouteHash()}#${encodeURIComponent(id)}`);
    }

    return true;
  }

  function sectionLink(id) {
    return `${location.href.split('#')[0]}${currentRouteHash()}#${encodeURIComponent(id)}`;
  }

  /* ------------------------------------------------------------------------
     Búsqueda
     ------------------------------------------------------------------------ */

  function openSearch() {
    if (!state.manifest) return;
    closeDrawer(false);
    state.searchReturnFocus = document.activeElement;
    state.searchSelected = -1;
    el.searchInput.value = '';
    el.searchOverlay.hidden = false;
    el.searchBtn?.setAttribute('aria-expanded', 'true');
    lockBody('search');
    renderSearchResults('');
    window.requestAnimationFrame(() => el.searchInput.focus());

    if (!state.searchIndex) ensureSearchIndex();
  }

  function closeSearch(restoreFocus = true) {
    if (el.searchOverlay.hidden) return;
    window.clearTimeout(searchTimer);
    el.searchOverlay.hidden = true;
    el.searchBtn?.setAttribute('aria-expanded', 'false');
    state.searchSelected = -1;
    unlockBody('search');

    if (restoreFocus && state.searchReturnFocus?.focus) {
      state.searchReturnFocus.focus({ preventScroll: true });
    }
  }

  async function ensureSearchIndex() {
    if (state.searchIndex) return state.searchIndex;
    if (state.searchPromise) return state.searchPromise;

    state.searchPromise = (async () => {
      try {
        const data = await fetchJson('search-index.json');
        state.searchIndex = (data.entries || []).map(prepareSearchEntry);
      } catch (error) {
        console.warn('No se pudo cargar el índice completo, se buscará por títulos.', error);
        state.searchFailed = true;
        state.searchIndex = buildFallbackSearchEntries();
      } finally {
        state.searchPromise = null;
        if (!el.searchOverlay.hidden) renderSearchResults(el.searchInput.value);
      }
    })();

    return state.searchPromise;
  }

  function prepareSearchEntry(entry) {
    return {
      ...entry,
      _title: normalizeSearch(entry.t),
      _bootcamp: normalizeSearch(entry.bc),
      _headings: normalizeSearch((entry.h || []).join(' ')),
      _folder: normalizeSearch(entry.f || ''),
      _body: normalizeSearch(entry.x || ''),
    };
  }

  function buildFallbackSearchEntries() {
    const entries = [];
    for (const bootcamp of state.manifest?.bootcamps || []) {
      if (bootcamp.readme) {
        entries.push({
          b: bootcamp.slug,
          bc: bootcamp.title,
          f: 'Presentación',
          p: bootcamp.readme,
          t: bootcamp.readmeTitle || 'Presentación',
          h: [],
          x: bootcamp.description || '',
          readme: true,
        });
      }
      for (const file of state.flatBySlug.get(bootcamp.slug) || []) {
        entries.push({
          b: bootcamp.slug,
          bc: bootcamp.title,
          f: folderLabelFor(file.path),
          p: file.path,
          t: file.title,
          h: [],
          x: '',
        });
      }
    }
    return entries.map(prepareSearchEntry);
  }

  function renderSearchLoading() {
    el.searchResults.innerHTML =
      '<div class="search-loading"><span class="spinner" aria-hidden="true"></span><span>Preparando búsqueda…</span></div>';
  }

  function renderSearchResults(query) {
    if (el.searchOverlay.hidden) return;
    const value = String(query || '').trim();
    state.searchSelected = -1;

    if (!value) {
      renderSearchInitial();
      return;
    }

    if (!state.searchIndex) {
      renderSearchLoading();
      if (!state.searchPromise) ensureSearchIndex();
      return;
    }

    const rawTerms = value.split(/\s+/).filter(Boolean);
    const results = rankSearch(value);

    if (!results.length) {
      el.searchResults.innerHTML = `
        <div class="search-empty">
          No encontramos resultados para “${escapeHtml(value)}”.<br>
          Prueba con otra palabra o revisa la ortografía.
        </div>
      `;
      return;
    }

    const html = results
      .map(({ entry, score }, index) => {
        const snippet = makeSnippet(entry, rawTerms);
        const href = entry.readme
          ? buildBootcampHash(entry.b)
          : buildDocHash(entry.b, entry.p);

        return `
          <a class="search-result" href="${href}" data-search-item="${index}">
            <span class="sr-bootcamp">
              <strong>${escapeHtml(entry.bc)}</strong>
              <span>·</span>
              <span>${escapeHtml(entry.f || 'General')}</span>
              ${entry.readme ? '<span>· Presentación</span>' : ''}
            </span>
            <span class="sr-title">${highlightText(entry.t, rawTerms)}</span>
            ${snippet ? `<span class="sr-snippet">${highlightText(snippet, rawTerms)}</span>` : ''}
          </a>
        `;
      })
      .join('');

    el.searchResults.innerHTML = `
      <div class="search-group">${plural(results.length, 'resultado', 'resultados')}</div>
      ${html}
      ${
        state.searchFailed
          ? '<div class="search-empty" style="padding:16px 20px 22px">El índice completo no está disponible; se buscó solo por títulos y carpetas.</div>'
          : ''
      }
    `;
    el.searchResults.scrollTop = 0;
  }

  function renderSearchInitial() {
    const bootcamps = state.manifest?.bootcamps || [];
    const shortcuts = bootcamps
      .map(
        (bootcamp) => `
          <a class="search-shortcut" href="${buildBootcampHash(bootcamp.slug)}">
            <span class="search-shortcut-icon" style="--bc-color:${escapeAttr(safeColor(bootcamp.color))}" aria-hidden="true">${escapeHtml(bootcamp.icon || '📘')}</span>
            <span class="search-shortcut-text">
              <strong>${escapeHtml(bootcamp.title)}</strong>
              <span>${plural(bootcamp.lessonCount || 0, 'lección', 'lecciones')} · ${formatMinutes(bootcamp.minutes || 0)}</span>
            </span>
          </a>
        `,
      )
      .join('');

    el.searchResults.innerHTML = `
      ${
        bootcamps.length
          ? `<div class="search-group">Bootcamps</div><div class="search-shortcuts">${shortcuts}</div>`
          : '<div class="search-empty">Aún no hay bootcamps para explorar.</div>'
      }
      <div class="search-group">Buscar</div>
      <div class="search-empty" style="padding:14px 20px 22px">Escribe para buscar en títulos, carpetas y el contenido de las lecciones.</div>
    `;
  }

  function rankSearch(query) {
    const terms = String(query)
      .split(/\s+/)
      .map(normalizeSearch)
      .filter(Boolean);
    if (!terms.length || !state.searchIndex) return [];

    const strict = [];
    const loose = [];

    for (const entry of state.searchIndex) {
      let score = 0;
      let matched = 0;
      let all = true;

      for (const term of terms) {
        let termScore = 0;
        if (entry._title.includes(term)) {
          termScore += entry._title.startsWith(term) ? 120 : 90;
        }
        if (entry._bootcamp.includes(term)) termScore += 25;
        if (entry._headings.includes(term)) termScore += 35;
        if (entry._folder.includes(term)) termScore += 15;
        if (entry._body.includes(term)) termScore += 10;

        if (termScore === 0) all = false;
        else {
          matched += 1;
          score += termScore;
        }
      }

      if (!matched) continue;
      const result = { entry, score: score + matched * 4, matched };
      if (all) strict.push(result);
      else loose.push(result);
    }

    const list = strict.length ? strict : loose;
    list.sort((a, b) => b.score - a.score || a.entry.t.localeCompare(b.entry.t, 'es'));
    return list.slice(0, 30);
  }

  function makeSnippet(entry, rawTerms, maxLength = 210) {
    const text = String(entry.x || '').replace(/\s+/g, ' ').trim();
    if (!text) return '';

    const normalizedTerms = rawTerms.map(normalizeSearch).filter(Boolean);
    const sentences = text.split(/(?<=[.!?])\s+/);
    let chosen =
      sentences.find((sentence) =>
        normalizedTerms.some((term) => normalizeSearch(sentence).includes(term)),
      ) || text;

    chosen = chosen.trim();
    if (chosen.length > maxLength) {
      chosen = `${chosen.slice(0, maxLength).replace(/\s+\S*$/, '').trim()}…`;
    }
    return chosen;
  }

  function highlightText(text, rawTerms) {
    const terms = Array.from(
      new Set(rawTerms.map((term) => term.trim()).filter((term) => term.length >= 2)),
    ).sort((a, b) => b.length - a.length);

    const html = escapeHtml(text);
    if (!terms.length) return html;

    const pattern = terms
      .map((term) => escapeRegExp(escapeHtml(term)))
      .filter(Boolean)
      .join('|');
    if (!pattern) return html;

    return html.replace(new RegExp(`(${pattern})`, 'gi'), '<mark>$1</mark>');
  }

  function updateSearchSelection() {
    const items = $$('[data-search-item]', el.searchResults);
    items.forEach((item, index) => {
      item.classList.toggle('is-selected', index === state.searchSelected);
    });
    items[state.searchSelected]?.scrollIntoView({ block: 'nearest' });
  }

  function moveSearchSelection(delta) {
    const items = $$('[data-search-item]', el.searchResults);
    if (!items.length) return;
    let next = state.searchSelected + delta;
    if (next < 0) next = items.length - 1;
    if (next >= items.length) next = 0;
    state.searchSelected = next;
    updateSearchSelection();
  }

  function onSearchInput() {
    window.clearTimeout(searchTimer);
    const query = el.searchInput.value;

    if (!query.trim()) {
      renderSearchResults('');
      return;
    }

    if (!state.searchIndex) {
      renderSearchLoading();
      if (!state.searchPromise) ensureSearchIndex();
      return;
    }

    searchTimer = window.setTimeout(() => {
      if (!el.searchOverlay.hidden) renderSearchResults(el.searchInput.value);
    }, 70);
  }

  function onSearchKeydown(event) {
    if (event.key === 'Escape') {
      event.preventDefault();
      closeSearch(true);
      return;
    }
    if (event.key === 'ArrowDown') {
      event.preventDefault();
      moveSearchSelection(1);
      return;
    }
    if (event.key === 'ArrowUp') {
      event.preventDefault();
      moveSearchSelection(-1);
      return;
    }
    if (event.key === 'Enter') {
      const items = $$('[data-search-item]', el.searchResults);
      if (!items.length) return;
      event.preventDefault();
      const target = items[state.searchSelected] || items[0];
      target.click();
    }
  }

  /* ------------------------------------------------------------------------
     Acciones sobre el contenido
     ------------------------------------------------------------------------ */

  async function onAppClick(event) {
    const searchTrigger = event.target.closest('[data-open-search]');
    if (searchTrigger) {
      event.preventDefault();
      openSearch();
      return;
    }

    const retry = event.target.closest('[data-retry]');
    if (retry) {
      if (!state.manifest) window.location.reload();
      else await handleRoute();
      return;
    }

    const diagramButton = event.target.closest('[data-open-diagram]');
    if (diagramButton) {
      event.preventDefault();
      openDiagramViewer(diagramButton.closest('.mermaid'));
      return;
    }

    const diagram = event.target.closest('.prose .mermaid');
    if (diagram) {
      event.preventDefault();
      openDiagramViewer(diagram);
      return;
    }

    const image = event.target.closest('.prose img');
    if (image) {
      event.preventDefault();
      openLightbox(image);
      return;
    }

    const completeButton = event.target.closest('[data-complete]');
    if (completeButton) {
      toggleLessonComplete(completeButton);
      return;
    }

    const copyLinkButton = event.target.closest('[data-copy-link]');
    if (copyLinkButton) {
      const copied = await copyText(location.href);
      showToast(copied ? 'Enlace copiado' : 'No se pudo copiar el enlace', copied ? 'check' : 'x');
      return;
    }

    const copyCodeButton = event.target.closest('[data-copy-code]');
    if (copyCodeButton) {
      const code = copyCodeButton.closest('.code-shell')?.querySelector('pre code');
      if (!code) return;
      const copied = await copyText(code.textContent || '');
      if (copied) {
        copyCodeButton.classList.add('is-copied');
        const label = copyCodeButton.querySelector('span');
        if (label) label.textContent = 'Copiado';
        window.setTimeout(() => {
          copyCodeButton.classList.remove('is-copied');
          if (label) label.textContent = 'Copiar';
        }, 1600);
      } else {
        showToast('No se pudo copiar el código', 'x');
      }
      return;
    }

    const headingButton = event.target.closest('[data-heading-anchor]');
    if (headingButton) {
      const id = headingButton.dataset.headingAnchor;
      if (!id) return;
      scrollToHeading(id, { smooth: false, updateHash: true });
      const copied = await copyText(sectionLink(id));
      showToast(copied ? 'Enlace a la sección copiado' : 'No se pudo copiar el enlace', copied ? 'check' : 'x');
      return;
    }

    const anchor = event.target.closest('a[href]');
    if (anchor) {
      const href = anchor.getAttribute('href') || '';
      if (href.startsWith('#') && !href.startsWith('#/')) {
        const id = safeDecode(href.slice(1));
        if (id) {
          event.preventDefault();
          scrollToHeading(id, { smooth: true, updateHash: true });
        }
      }
    }
  }

  function toggleLessonComplete(button) {
    const key = button.dataset.complete;
    if (!key) return;

    const done = !state.progress.has(key);
    if (done) state.progress.add(key);
    else state.progress.delete(key);
    persistSet(STORAGE.progress, state.progress);

    button.classList.toggle('is-done', done);
    button.setAttribute('aria-pressed', String(done));
    const label = button.querySelector('.complete-label');
    if (label) label.textContent = done ? 'Completada' : 'Marcar como completada';

    renderSidebar();
    showToast(done ? 'Lección completada' : 'Lección marcada como pendiente', done ? 'check' : 'file');
  }

  /* ------------------------------------------------------------------------
     Lightbox
     ------------------------------------------------------------------------ */

  function openLightbox(image) {
    if (!image?.src) return;
    state.lightboxReturnFocus = document.activeElement;
    el.lightboxImg.src = image.currentSrc || image.src;
    el.lightboxImg.alt = image.alt || '';
    el.lightboxCaption.textContent = image.alt || '';
    el.lightbox.hidden = false;
    lockBody('lightbox');
    el.lightboxClose.focus({ preventScroll: true });
  }

  function closeLightbox(restoreFocus = true) {
    if (el.lightbox.hidden) return;
    el.lightbox.hidden = true;
    el.lightboxImg.removeAttribute('src');
    unlockBody('lightbox');
    if (restoreFocus) state.lightboxReturnFocus?.focus?.({ preventScroll: true });
  }

  /* ------------------------------------------------------------------------
     Visor de diagramas
     ------------------------------------------------------------------------ */

  const DIAGRAM_MIN_SCALE = 0.1;
  const DIAGRAM_MAX_SCALE = 6;

  function openDiagramViewer(mermaid) {
    const svg = mermaid?.querySelector('svg');
    if (!svg || !el.diagramViewer || !el.diagramCanvas || !el.diagramStage) return;

    const viewBox = svg.viewBox?.baseVal;
    const box = svg.getBoundingClientRect();
    const width = Math.max(1, viewBox?.width || box.width || 800);
    const height = Math.max(1, viewBox?.height || box.height || 600);

    state.diagramNatural = { width, height };
    state.diagramScale = 1;
    state.diagramReturnFocus = document.activeElement;

    const clone = svg.cloneNode(true);
    clone.removeAttribute('style');
    clone.removeAttribute('width');
    clone.removeAttribute('height');
    clone.setAttribute('preserveAspectRatio', 'xMidYMid meet');

    el.diagramCanvas.replaceChildren(clone);
    el.diagramCanvas.style.width = `${width}px`;
    el.diagramCanvas.style.height = `${height}px`;
    if (el.diagramZoomValue) el.diagramZoomValue.textContent = '100%';

    const heading = document.querySelector('.doc-head h1')?.textContent?.trim();
    if (el.diagramTitle) el.diagramTitle.textContent = heading ? `Diagrama · ${heading}` : 'Diagrama';

    el.diagramViewer.hidden = false;
    lockBody('diagram');

    const fit = diagramFitScale();
    const initial = fit >= 1 ? Math.min(fit, 2) : 1;
    setDiagramScale(initial, null, null, { preserveScroll: false });
    scrollDiagramToStart();
    el.diagramClose?.focus({ preventScroll: true });
  }

  function closeDiagramViewer(restoreFocus = true) {
    if (!el.diagramViewer || el.diagramViewer.hidden) return;
    el.diagramViewer.hidden = true;
    el.diagramCanvas.replaceChildren();
    el.diagramCanvas.style.width = '';
    el.diagramCanvas.style.height = '';
    state.diagramNatural = { width: 0, height: 0 };
    state.diagramScale = 1;
    diagramDrag = null;
    diagramPinch = null;
    el.diagramStage?.classList.remove('is-dragging');
    unlockBody('diagram');
    if (restoreFocus) state.diagramReturnFocus?.focus?.({ preventScroll: true });
  }

  function diagramFitScale() {
    const natural = state.diagramNatural;
    const stage = el.diagramStage;
    if (!stage || !natural.width) return 1;

    const styles = window.getComputedStyle(stage);
    const paddingX =
      (Number.parseFloat(styles.paddingLeft) || 0) + (Number.parseFloat(styles.paddingRight) || 0);
    const paddingY =
      (Number.parseFloat(styles.paddingTop) || 0) + (Number.parseFloat(styles.paddingBottom) || 0);
    const availableWidth = Math.max(40, stage.clientWidth - paddingX);
    const availableHeight = Math.max(40, stage.clientHeight - paddingY);
    return Math.min(availableWidth / natural.width, availableHeight / natural.height);
  }

  function scrollDiagramToStart() {
    const stage = el.diagramStage;
    const canvas = el.diagramCanvas;
    if (!stage || !canvas) return;

    const styles = window.getComputedStyle(stage);
    const paddingLeft = Number.parseFloat(styles.paddingLeft) || 0;
    const node = canvas.querySelector('svg g.node');
    let focusX = 0;

    if (node) {
      const nodeRect = node.getBoundingClientRect();
      const canvasRect = canvas.getBoundingClientRect();
      focusX = nodeRect.left - canvasRect.left + nodeRect.width / 2;
    }

    stage.scrollLeft = Math.max(0, paddingLeft + focusX - stage.clientWidth / 2);
    stage.scrollTop = 0;
  }

  function fitDiagram() {
    if (!el.diagramViewer || el.diagramViewer.hidden) return;
    setDiagramScale(diagramFitScale());
  }

  function zoomDiagram(factor) {
    if (!el.diagramViewer || el.diagramViewer.hidden) return;
    setDiagramScale(state.diagramScale * factor);
  }

  function setDiagramScale(scale, anchorX = null, anchorY = null, { preserveScroll = true } = {}) {
    const stage = el.diagramStage;
    const canvas = el.diagramCanvas;
    if (!stage || !canvas || !state.diagramNatural.width) return;

    const next = Math.min(
      DIAGRAM_MAX_SCALE,
      Math.max(DIAGRAM_MIN_SCALE, Number(scale) || 1),
    );
    const stageRect = stage.getBoundingClientRect();
    const oldRect = canvas.getBoundingClientRect();
    const x = Number.isFinite(anchorX) ? anchorX : stageRect.left + stage.clientWidth / 2;
    const y = Number.isFinite(anchorY) ? anchorY : stageRect.top + stage.clientHeight / 2;
    const relativeX = oldRect.width ? (x - oldRect.left) / oldRect.width : 0.5;
    const relativeY = oldRect.height ? (y - oldRect.top) / oldRect.height : 0.5;

    state.diagramScale = next;
    canvas.style.width = `${state.diagramNatural.width * next}px`;
    canvas.style.height = `${state.diagramNatural.height * next}px`;
    if (el.diagramZoomValue) el.diagramZoomValue.textContent = `${Math.round(next * 100)}%`;

    if (!preserveScroll) return;

    const newRect = canvas.getBoundingClientRect();
    stage.scrollLeft += newRect.left + relativeX * newRect.width - x;
    stage.scrollTop += newRect.top + relativeY * newRect.height - y;
  }

  function onDiagramWheel(event) {
    if (!el.diagramViewer || el.diagramViewer.hidden) return;
    event.preventDefault();
    const factor = Math.min(2, Math.max(0.5, Math.exp(-event.deltaY * 0.0015)));
    setDiagramScale(state.diagramScale * factor, event.clientX, event.clientY);
  }

  function onDiagramDoubleClick(event) {
    if (event.target.closest('button')) return;
    event.preventDefault();
    setDiagramScale(state.diagramScale * 1.6, event.clientX, event.clientY);
  }

  function onDiagramPointerDown(event) {
    if (event.pointerType !== 'mouse' || event.button !== 0 || event.target.closest('button')) {
      return;
    }
    const stage = el.diagramStage;
    diagramDrag = {
      pointerId: event.pointerId,
      x: event.clientX,
      y: event.clientY,
      left: stage.scrollLeft,
      top: stage.scrollTop,
    };
    stage.classList.add('is-dragging');
    try {
      stage.setPointerCapture(event.pointerId);
    } catch {
      /* El navegador puede rechazar la captura en algunos casos. */
    }
    event.preventDefault();
  }

  function onDiagramPointerMove(event) {
    if (!diagramDrag || event.pointerId !== diagramDrag.pointerId) return;
    const stage = el.diagramStage;
    stage.scrollLeft = diagramDrag.left - (event.clientX - diagramDrag.x);
    stage.scrollTop = diagramDrag.top - (event.clientY - diagramDrag.y);
  }

  function endDiagramDrag(event) {
    if (!diagramDrag) return;
    if (event?.pointerId !== undefined && event.pointerId !== diagramDrag.pointerId) return;
    const stage = el.diagramStage;
    stage?.classList.remove('is-dragging');
    try {
      if (stage?.hasPointerCapture?.(diagramDrag.pointerId)) {
        stage.releasePointerCapture(diagramDrag.pointerId);
      }
    } catch {
      /* Nada que liberar. */
    }
    diagramDrag = null;
  }

  function onDiagramTouchStart(event) {
    if (event.touches.length !== 2) {
      diagramPinch = null;
      return;
    }
    const first = event.touches[0];
    const second = event.touches[1];
    diagramPinch = {
      distance: Math.max(1, Math.hypot(first.clientX - second.clientX, first.clientY - second.clientY)),
      scale: state.diagramScale,
      x: (first.clientX + second.clientX) / 2,
      y: (first.clientY + second.clientY) / 2,
    };
  }

  function onDiagramTouchMove(event) {
    if (!diagramPinch || event.touches.length !== 2) return;
    event.preventDefault();
    const first = event.touches[0];
    const second = event.touches[1];
    const distance = Math.hypot(first.clientX - second.clientX, first.clientY - second.clientY);
    setDiagramScale(
      diagramPinch.scale * (distance / diagramPinch.distance),
      diagramPinch.x,
      diagramPinch.y,
    );
  }

  function onDiagramTouchEnd(event) {
    if (event.touches.length < 2) diagramPinch = null;
  }

  /* ------------------------------------------------------------------------
     Atajos globales y scroll
     ------------------------------------------------------------------------ */

  function onGlobalKeydown(event) {
    if (el.diagramViewer && !el.diagramViewer.hidden) {
      if (event.key === 'Escape') {
        closeDiagramViewer(true);
        return;
      }
      if (!event.ctrlKey && !event.metaKey && !event.altKey) {
        if (event.key === '+' || event.key === '=') {
          event.preventDefault();
          zoomDiagram(1.25);
          return;
        }
        if (event.key === '-' || event.key === '_') {
          event.preventDefault();
          zoomDiagram(0.8);
          return;
        }
        if (event.key === '0') {
          event.preventDefault();
          fitDiagram();
          return;
        }
      }
      return;
    }

    if (event.key === 'Escape') {
      if (!el.lightbox.hidden) {
        closeLightbox(true);
        return;
      }
      if (!el.searchOverlay.hidden) {
        closeSearch(true);
        return;
      }
      if (state.drawerOpen) {
        closeDrawer(true);
        return;
      }
    }

    const target = event.target;
    const isTyping =
      target instanceof HTMLElement &&
      (target.matches('input, textarea, select') || target.isContentEditable);

    const wantsSearch =
      (event.key === '/' && !isTyping && !event.metaKey && !event.ctrlKey && !event.altKey) ||
      ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'k');

    if (wantsSearch && el.searchOverlay.hidden) {
      event.preventDefault();
      openSearch();
    }
  }

  function onScroll() {
    if (scrollTicking) return;
    scrollTicking = true;

    window.requestAnimationFrame(() => {
      scrollTicking = false;
      const offset = window.scrollY;
      el.topbar?.classList.toggle('is-scrolled', offset > 8);
      if (el.toTop) el.toTop.hidden = !(offset > 700 && state.route?.name === 'doc');
      updateReadingProgress();
    });
  }

  function updateReadingProgress() {
    if (!el.readingProgress) return;

    const content = document.getElementById('docContent');
    if (
      state.route?.name !== 'doc' ||
      !content ||
      content.querySelector('.loading-block') ||
      content.querySelector('.error-state')
    ) {
      el.readingProgress.style.width = '0%';
      return;
    }

    const top = window.scrollY + content.getBoundingClientRect().top;
    const headerHeight = 84;
    const start = top - headerHeight;
    const distance = Math.max(1, content.offsetHeight - window.innerHeight + 220);
    const percent = Math.min(100, Math.max(0, ((window.scrollY - start) / distance) * 100));
    el.readingProgress.style.width = `${percent}%`;
  }
})();
