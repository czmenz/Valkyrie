(function () {
	const CATEGORIES = window.VALKYRIE_CATEGORIES || [];
	const FRAMEWORKS = window.VALKYRIE_FRAMEWORKS || [];

	const CONFIG_METHOD_NAMES = new Set([
		"SaveConfig",
		"LoadConfig",
		"DeleteConfig",
		"ListConfigs",
		"SetAutoload",
		"LoadAutoload",
	]);

	// DOM Refs
	const htmlEl = document.documentElement;
	const guidedView = document.getElementById("guidedView");
	const guidedBackBtn = document.getElementById("guidedBackBtn");
	const guidedSkipBtn = document.getElementById("guidedSkipBtn");
	const guidedProgress = document.getElementById("guidedProgress");
	const guidedContent = document.getElementById("guidedContent");

	const docsShell = document.getElementById("docsShell");
	const sidebarBackdrop = document.getElementById("sidebarBackdrop");
	const mobileMenuBtn = document.getElementById("mobileMenuBtn");
	const sidebarNavRoot = document.getElementById("sidebarNavRoot");

	const searchWrap = document.querySelector(".sidebar-search-wrap");
	const searchInput = document.getElementById("searchInput");
	const searchClearBtn = document.getElementById("searchClearBtn");
	const searchCancelBtn = document.getElementById("searchCancelBtn");

	const compactNavBar = document.getElementById("compactNavBar");
	const compactBreadcrumb = document.getElementById("compactBreadcrumb");
	const compactTitle = document.getElementById("compactTitle");
	const topSegments = document.getElementById("topSegments");
	const downloadSampleBtn = document.getElementById("downloadSampleBtn");
	const docMain = document.getElementById("docMain");
	const pageEyebrow = document.getElementById("pageEyebrow");
	const largeTitle = document.getElementById("largeTitle");
	const pageBody = document.getElementById("pageBody");

	const themeToggleBtn = document.getElementById("themeToggleBtn");
	const themeIconWrap = document.getElementById("themeIconWrap");
	const themeToggleLabel = document.getElementById("themeToggleLabel");
	const restartGuideBtn = document.getElementById("restartGuideBtn");
	const toastEl = document.getElementById("toast");

	// State (tab-scoped in memory + sessionStorage; localStorage ONLY for theme)
	const state = {
		step: 1,
		intent: null,
		searchQuery: "",
		expandedGroups: {
			gettingStarted: false,
			api: true,
			elements: true,
		},
		route: {
			mode: "start",
			fwId: FRAMEWORKS[0]?.id || "halcyon",
			section: "overview",
			sub: null,
			filter: null,
		},
	};

	const INTENT_OPTIONS = [
		{
			id: "ui-menu",
			title: "A UI menu for a script",
			desc: "Create windows, tabs, sections, and interactive controls.",
			targetSection: "overview",
			expandGroup: "gettingStarted",
		},
		{
			id: "configs",
			title: "Config saving and loading",
			desc: "Save, load, delete, and autoload JSON configuration presets.",
			targetSection: "api",
			targetSub: "config",
		},
		{
			id: "notify-keybinds",
			title: "Notifications and keybinds",
			desc: "Trigger toast notifications and bindable Toggle / Hold / Always keys.",
			targetSection: "elements",
			targetFilter: "notify-keybind",
		},
		{
			id: "template",
			title: "I just want a working template",
			desc: "Jump directly to the ready-to-run script and download it.",
			targetSection: "sample",
		},
		{
			id: "browse",
			title: "Just browsing",
			desc: "Open the overview with all documentation sections ready.",
			targetSection: "overview",
			expandAll: true,
		},
	];

	let toastTimer = null;

	// SVG Helpers (SF Symbols style, zero unicode emojis)
	const CHEVRON_SVG = `<svg class="inset-chevron" viewBox="0 0 12 16" fill="none" aria-hidden="true"><path d="M4 3.25L8.75 8 4 12.75" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
	const DISCLOSURE_SVG = (open) =>
		`<svg class="nav-disclosure ${open ? "open" : ""}" viewBox="0 0 12 16" fill="none" aria-hidden="true"><path d="M4 3.25L8.75 8 4 12.75" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
	const SUN_SVG = `<svg class="sf-icon" viewBox="0 0 16 16" fill="none" aria-hidden="true"><circle cx="8" cy="8" r="3.2" stroke="currentColor" stroke-width="1.3"/><path d="M8 1.5v1.4M8 13.1v1.4M1.5 8h1.4M13.1 8h1.4M3.4 3.4l1 1M11.6 11.6l1 1M12.6 3.4l-1 1M4.4 11.6l-1 1" stroke="currentColor" stroke-width="1.3" stroke-linecap="round"/></svg>`;
	const MOON_SVG = `<svg class="sf-icon" viewBox="0 0 16 16" fill="none" aria-hidden="true"><path d="M13.2 9.8A5.5 5.5 0 016.2 2.8a5.5 5.5 0 107 7z" stroke="currentColor" stroke-width="1.3" stroke-linejoin="round"/></svg>`;

	function escapeHtml(str) {
		return String(str)
			.replace(/&/g, "&amp;")
			.replace(/</g, "&lt;")
			.replace(/>/g, "&gt;")
			.replace(/"/g, "&quot;");
	}

	function showToast(msg) {
		toastEl.textContent = msg;
		toastEl.classList.add("show");
		clearTimeout(toastTimer);
		toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2000);
	}

	function copyText(text, label) {
		if (navigator.clipboard && navigator.clipboard.writeText) {
			navigator.clipboard.writeText(text).then(
				() => showToast(`Copied ${label || "code"}`),
				() => fallbackCopy(text, label)
			);
		} else {
			fallbackCopy(text, label);
		}
	}

	function fallbackCopy(text, label) {
		const ta = document.createElement("textarea");
		ta.value = text;
		ta.style.position = "fixed";
		ta.style.opacity = "0";
		document.body.appendChild(ta);
		ta.select();
		try {
			document.execCommand("copy");
			showToast(`Copied ${label || "code"}`);
		} catch (_) {
			showToast("Copy failed");
		}
		ta.remove();
	}

	function downloadSample(fw) {
		if (!fw) return;
		const code = fw._liveSampleCode || fw.sampleCode;
		const blob = new Blob([code], { type: "text/plain;charset=utf-8" });
		const url = URL.createObjectURL(blob);
		const a = document.createElement("a");
		a.href = url;
		a.download = fw.sampleFilename || "Sample.lua";
		document.body.appendChild(a);
		a.click();
		a.remove();
		setTimeout(() => URL.revokeObjectURL(url), 500);
		showToast(`Downloaded ${a.download}`);
	}

	async function fetchLiveSample(fw) {
		if (!fw || !fw.rawSampleUrl || fw._liveSampleFetched) return;
		fw._liveSampleFetched = true;
		if (window.location.protocol === "file:") return;
		try {
			const res = await fetch(fw.rawSampleUrl, { cache: "no-store" });
			if (res.ok) {
				const text = await res.text();
				if (text && text.trim().length > 0) {
					fw._liveSampleCode = text;
					if (state.route.mode === "docs" && state.route.fwId === fw.id && state.route.section === "sample") {
						renderMainContent(fw);
					}
				}
			}
		} catch (_) {
		}
	}

	function getFramework(id) {
		return FRAMEWORKS.find((f) => f.id === id) || FRAMEWORKS[0];
	}

	function getNonEmptyCategories() {
		return CATEGORIES.filter((cat) => {
			if (cat.id === "all") return false;
			return FRAMEWORKS.some((fw) => fw.category === cat.id);
		});
	}

	function buildHash(fwId, section, sub, filter) {
		let h = `#/${fwId}/${section}`;
		if (sub) h += `/${sub}`;
		if (filter) h += `?filter=${encodeURIComponent(filter)}`;
		return h;
	}

	function navigate(hash) {
		if (window.location.hash === hash) {
			handleHashChange();
		} else {
			window.location.hash = hash;
		}
	}

	function parseHash() {
		const raw = window.location.hash || "";
		const [pathPart, queryPart] = raw.replace(/^#\/?/, "").split("?");
		const segments = pathPart.split("/").filter(Boolean);
		const params = new URLSearchParams(queryPart || "");
		const filter = params.get("filter");

		if (segments.length === 0) {
			const remembered = sessionStorage.getItem("valkyrie_guided_done");
			if (remembered) {
				return {
					mode: "docs",
					fwId: FRAMEWORKS[0]?.id || "halcyon",
					section: "overview",
					sub: null,
					filter: null,
				};
			}
			return { mode: "start" };
		}

		if (segments[0] === "start") {
			return { mode: "start" };
		}

		const fw = getFramework(segments[0]);
		const section = segments[1] || "overview";
		const sub = segments[2] || null;

		return {
			mode: "docs",
			fwId: fw.id,
			section,
			sub,
			filter,
		};
	}

	function handleHashChange() {
		const parsed = parseHash();
		state.route = parsed;
		closeMobileSidebar();

		if (parsed.mode === "start") {
			renderGuidedStart();
		} else {
			renderDocsShell();
		}
	}

	// ── Step 1: Guided Flow ──────────────────────────────────
	function renderGuidedStart() {
		docsShell.classList.add("hidden");
		guidedView.classList.remove("hidden");

		const showQ2 = state.step === 2 && FRAMEWORKS.length > 1;
		guidedBackBtn.classList.toggle("hidden", !showQ2);

		const totalDots = FRAMEWORKS.length > 1 ? 2 : 1;
		let dotsHtml = "";
		for (let i = 1; i <= totalDots; i++) {
			const cls = i === state.step ? "active" : i < state.step ? "done" : "";
			dotsHtml += `<span class="progress-dot ${cls}"></span>`;
		}
		guidedProgress.innerHTML = dotsHtml;

		if (!showQ2) {
			guidedContent.innerHTML = `
				<h1 class="guided-heading">What are you building?</h1>
				<p class="guided-subtitle">Pick a starting point and we will take you right to the relevant part of the docs.</p>
				<div class="inset-group">
					${INTENT_OPTIONS.map(
						(opt) => `
						<button class="inset-row" type="button" data-intent-id="${escapeHtml(opt.id)}">
							<div class="inset-row-text">
								<div class="inset-row-title">${escapeHtml(opt.title)}</div>
								<div class="inset-row-sub">${escapeHtml(opt.desc)}</div>
							</div>
							${CHEVRON_SVG}
						</button>`
					).join("")}
				</div>
			`;

			guidedContent.querySelectorAll("[data-intent-id]").forEach((btn) => {
				btn.addEventListener("click", () => {
					const chosen = INTENT_OPTIONS.find((o) => o.id === btn.dataset.intentId);
					if (!chosen) return;
					state.intent = chosen;
					if (FRAMEWORKS.length > 1) {
						state.step = 2;
						renderGuidedStart();
					} else {
						finishGuidedSelection(FRAMEWORKS[0], chosen);
					}
				});
			});
		} else {
			const nonEmptyCats = getNonEmptyCategories();
			guidedContent.innerHTML = `
				<h1 class="guided-heading">Which style?</h1>
				<p class="guided-subtitle">Choose a UI category to open its documentation.</p>
				<div class="inset-group">
					${nonEmptyCats
						.map((cat) => {
							const matching = FRAMEWORKS.filter((f) => f.category === cat.id);
							const tags = matching.map((m) => `${m.name} (${m.styleTag})`).join(" • ");
							return `
								<button class="inset-row" type="button" data-cat-pick="${escapeHtml(cat.id)}">
									<div class="inset-row-text">
										<div class="inset-row-title">${escapeHtml(cat.label)}</div>
										<div class="inset-row-sub">${escapeHtml(tags)}</div>
									</div>
									${CHEVRON_SVG}
								</button>`;
						})
						.join("")}
				</div>
			`;

			guidedContent.querySelectorAll("[data-cat-pick]").forEach((btn) => {
				btn.addEventListener("click", () => {
					const fw = FRAMEWORKS.find((f) => f.category === btn.dataset.catPick) || FRAMEWORKS[0];
					finishGuidedSelection(fw, state.intent || INTENT_OPTIONS[0]);
				});
			});
		}
	}

	function finishGuidedSelection(fw, intent) {
		sessionStorage.setItem("valkyrie_guided_done", "1");
		sessionStorage.setItem("valkyrie_last_intent", intent.id);

		if (intent.expandAll) {
			state.expandedGroups.gettingStarted = true;
			state.expandedGroups.api = true;
			state.expandedGroups.elements = true;
		} else if (intent.expandGroup) {
			state.expandedGroups[intent.expandGroup] = true;
		}

		state.step = 1;
		const target = buildHash(fw.id, intent.targetSection, intent.targetSub, intent.targetFilter);
		navigate(target);
	}

	guidedBackBtn.addEventListener("click", () => {
		if (state.step > 1) {
			state.step = 1;
			renderGuidedStart();
		}
	});

	guidedSkipBtn.addEventListener("click", () => {
		sessionStorage.setItem("valkyrie_guided_done", "1");
		navigate(buildHash(FRAMEWORKS[0]?.id || "halcyon", "overview"));
	});

	// ── Step 2: Documentation Shell ──────────────────────────
	function renderDocsShell() {
		guidedView.classList.add("hidden");
		docsShell.classList.remove("hidden");

		const fw = getFramework(state.route.fwId);
		fetchLiveSample(fw);
		renderSidebar(fw);
		renderMainContent(fw);
	}

	function renderSidebar(fw) {
		const q = state.searchQuery.trim().toLowerCase();
		if (q) {
			sidebarNavRoot.innerHTML = renderSearchSidebarResults(q);
			bindSidebarSearchClicks();
			return;
		}

		const { section, sub } = state.route;

		const fwListHtml = FRAMEWORKS.map(
			(item) => {
				const isAlpha = /alpha/i.test(item.version || "");
				return `
			<button type="button" class="fw-pill-item ${item.id === fw.id ? "active" : ""}" data-nav-fw="${escapeHtml(item.id)}">
				<span>${escapeHtml(item.name)}</span>
				<span class="fw-version-badge ${isAlpha ? "alpha" : ""}">${escapeHtml(item.version)}</span>
			</button>`;
			}
		).join("");

		const apiItems = [
			{ id: "library", label: "Library" },
			{ id: "window", label: "Window" },
			{ id: "tab", label: "Tab" },
			{ id: "config", label: "Config" },
		];

		const navHtml = `
			<div class="sidebar-section-label">Frameworks</div>
			${fwListHtml}

			<div class="sidebar-section-label">${escapeHtml(fw.name)}</div>
			<div class="nav-tree">
				<button type="button" class="nav-item ${section === "overview" ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "overview"))}">
					<span>Overview</span>
				</button>

				<button type="button" class="nav-item ${section === "getting-started" ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "getting-started"))}" data-toggle-group="gettingStarted">
					<span>Getting Started</span>
					${DISCLOSURE_SVG(state.expandedGroups.gettingStarted || section === "getting-started")}
				</button>
				<div class="nav-sublist ${state.expandedGroups.gettingStarted || section === "getting-started" ? "" : "collapsed"}">
					<button type="button" class="nav-item sub ${section === "getting-started" && !sub ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "getting-started"))}">Quick Start</button>
					<button type="button" class="nav-item sub ${section === "getting-started" && sub === "options" ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "getting-started", "options"))}">Init Options</button>
				</div>

				<button type="button" class="nav-item ${section === "api" && !sub ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "api"))}" data-toggle-group="api">
					<span>API Reference</span>
					${DISCLOSURE_SVG(state.expandedGroups.api || section === "api")}
				</button>
				<div class="nav-sublist ${state.expandedGroups.api || section === "api" ? "" : "collapsed"}">
					${apiItems
						.map(
							(it) =>
								`<button type="button" class="nav-item sub ${section === "api" && sub === it.id ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "api", it.id))}">${escapeHtml(it.label)}</button>`
						)
						.join("")}
				</div>

				<button type="button" class="nav-item ${section === "elements" && !sub ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "elements"))}" data-toggle-group="elements">
					<span>UI Elements</span>
					${DISCLOSURE_SVG(state.expandedGroups.elements || section === "elements")}
				</button>
				<div class="nav-sublist ${state.expandedGroups.elements || section === "elements" ? "" : "collapsed"}">
					${fw.elements
						.map(
							(el) =>
								`<button type="button" class="nav-item sub ${section === "elements" && sub === el.id ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "elements", el.id))}">${escapeHtml(el.title)}</button>`
						)
						.join("")}
				</div>

				<button type="button" class="nav-item ${section === "sample" ? "active" : ""}" data-route="${escapeHtml(buildHash(fw.id, "sample"))}">
					<span>Full Sample</span>
				</button>
			</div>
		`;

		sidebarNavRoot.innerHTML = navHtml;

		sidebarNavRoot.querySelectorAll("[data-nav-fw]").forEach((btn) => {
			btn.addEventListener("click", () => {
				navigate(buildHash(btn.dataset.navFw, state.route.section, state.route.sub));
			});
		});

		sidebarNavRoot.querySelectorAll("[data-route]").forEach((btn) => {
			btn.addEventListener("click", () => {
				const grp = btn.dataset.toggleGroup;
				if (grp) {
					state.expandedGroups[grp] = true;
				}
				navigate(btn.dataset.route);
			});
		});
	}

	function renderSearchSidebarResults(q) {
		const matches = [];
		FRAMEWORKS.forEach((fw) => {
			if (fw.name.toLowerCase().includes(q) || fw.styleTag.toLowerCase().includes(q)) {
				matches.push({
					label: fw.name,
					sub: `${fw.version} • Overview`,
					route: buildHash(fw.id, "overview"),
				});
			}
			fw.initOptions.forEach((opt) => {
				if (opt.name.toLowerCase().includes(q) || opt.desc.toLowerCase().includes(q)) {
					matches.push({
						label: `Init.${opt.name}`,
						sub: `${fw.name} • Getting Started`,
						route: buildHash(fw.id, "getting-started", "options"),
					});
				}
			});
			fw.libraryMethods.forEach((m) => {
				if (m.name.toLowerCase().includes(q) || m.desc.toLowerCase().includes(q)) {
					const isCfg = isConfigMethod(m.name);
					matches.push({
						label: m.name,
						sub: `${fw.name} • ${isCfg ? "Config API" : "Library API"}`,
						route: buildHash(fw.id, "api", isCfg ? "config" : "library"),
					});
				}
			});
			fw.windowMethods.forEach((m) => {
				if (m.name.toLowerCase().includes(q) || m.desc.toLowerCase().includes(q)) {
					const isTab = m.name.startsWith("Tab:");
					matches.push({
						label: m.name,
						sub: `${fw.name} • ${isTab ? "Tab API" : "Window API"}`,
						route: buildHash(fw.id, "api", isTab ? "tab" : "window"),
					});
				}
			});
			fw.elements.forEach((el) => {
				if (
					el.title.toLowerCase().includes(q) ||
					el.method.toLowerCase().includes(q) ||
					el.summary.toLowerCase().includes(q)
				) {
					matches.push({
						label: el.title,
						sub: `${fw.name} • ${el.method}`,
						route: buildHash(fw.id, "elements", el.id),
					});
				}
			});
		});

		if (matches.length === 0) {
			return `<div class="sidebar-section-label">No results for "${escapeHtml(q)}"</div>`;
		}

		return `
			<div class="sidebar-section-label">Results (${matches.length})</div>
			<div class="nav-tree">
				${matches
					.slice(0, 24)
					.map(
						(m) => `
						<button type="button" class="nav-item" data-search-route="${escapeHtml(m.route)}">
							<div style="min-width:0;">
								<div style="font-size:13.5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${escapeHtml(m.label)}</div>
								<div style="font-size:11.5px;color:var(--text-secondary);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${escapeHtml(m.sub)}</div>
							</div>
						</button>`
					)
					.join("")}
			</div>
		`;
	}

	function bindSidebarSearchClicks() {
		sidebarNavRoot.querySelectorAll("[data-search-route]").forEach((btn) => {
			btn.addEventListener("click", () => {
				navigate(btn.dataset.searchRoute);
			});
		});
	}

	function isConfigMethod(name) {
		for (const key of CONFIG_METHOD_NAMES) {
			if (name.includes(key)) return true;
		}
		return false;
	}

	const rawCodeMap = new Map();

	const LUAU_KEYWORDS = new Set([
		"local", "function", "if", "then", "else", "elseif", "end", "return",
		"for", "in", "do", "while", "repeat", "until", "and", "or", "not",
		"true", "false", "nil", "break", "continue", "type", "export", "self",
	]);

	const LUAU_BUILTINS = new Set([
		"game", "workspace", "script", "Enum", "Color3", "UDim2", "UDim",
		"Vector2", "Vector3", "task", "math", "string", "table", "os",
		"pcall", "xpcall", "assert", "error", "warn", "print", "tostring",
		"tonumber", "pairs", "ipairs", "loadstring", "loadfile", "readfile",
		"writefile", "isfile", "isfolder", "getgenv", "Library", "Window", "Halcyon",
	]);

	function highlightLuau(source) {
		const src = String(source || "");
		const len = src.length;
		let i = 0;
		let out = "";

		while (i < len) {
			const ch = src[i];

			// Comments: --[[ ... ]] or -- ...
			if (ch === "-" && src[i + 1] === "-") {
				if (src.slice(i, i + 4) === "--[[") {
					const closeIdx = src.indexOf("]]", i + 4);
					const end = closeIdx === -1 ? len : closeIdx + 2;
					out += `<span class="tok-com">${escapeHtml(src.slice(i, end))}</span>`;
					i = end;
					continue;
				}
				const nl = src.indexOf("\n", i);
				const end = nl === -1 ? len : nl;
				out += `<span class="tok-com">${escapeHtml(src.slice(i, end))}</span>`;
				i = end;
				continue;
			}

			// Long strings [[ ... ]]
			if (ch === "[" && src[i + 1] === "[") {
				const closeIdx = src.indexOf("]]", i + 2);
				const end = closeIdx === -1 ? len : closeIdx + 2;
				out += `<span class="tok-str">${escapeHtml(src.slice(i, end))}</span>`;
				i = end;
				continue;
			}

			// Quoted strings "..." or '...'
			if (ch === '"' || ch === "'") {
				const quote = ch;
				let j = i + 1;
				while (j < len) {
					if (src[j] === "\\") {
						j += 2;
						continue;
					}
					if (src[j] === quote) {
						j += 1;
						break;
					}
					if (src[j] === "\n") break;
					j += 1;
				}
				out += `<span class="tok-str">${escapeHtml(src.slice(i, j))}</span>`;
				i = j;
				continue;
			}

			// Numbers (0x..., 1.5, 100)
			if (/[0-9]/.test(ch) || (ch === "." && /[0-9]/.test(src[i + 1] || ""))) {
				let j = i;
				if (ch === "0" && (src[j + 1] === "x" || src[j + 1] === "X")) {
					j += 2;
					while (j < len && /[0-9a-fA-F_]/.test(src[j])) j++;
				} else {
					while (j < len && /[0-9._eE]/.test(src[j])) j++;
				}
				out += `<span class="tok-num">${escapeHtml(src.slice(i, j))}</span>`;
				i = j;
				continue;
			}

			// Identifiers, keywords, builtins, methods (:Method / .Prop)
			if (/[a-zA-Z_]/.test(ch)) {
				const prevChar = i > 0 ? src[i - 1] : "";
				let j = i + 1;
				while (j < len && /[a-zA-Z0-9_]/.test(src[j])) j++;
				const word = src.slice(i, j);
				const nextChar = src[j] || "";

				if (LUAU_KEYWORDS.has(word)) {
					out += `<span class="tok-kw">${escapeHtml(word)}</span>`;
				} else if (prevChar === ":" || (prevChar === "." && nextChar === "(")) {
					out += `<span class="tok-fn">${escapeHtml(word)}</span>`;
				} else if (prevChar === ".") {
					out += `<span class="tok-prop">${escapeHtml(word)}</span>`;
				} else if (LUAU_BUILTINS.has(word)) {
					out += `<span class="tok-builtin">${escapeHtml(word)}</span>`;
				} else if (nextChar === "(") {
					out += `<span class="tok-fn">${escapeHtml(word)}</span>`;
				} else {
					out += escapeHtml(word);
				}
				i = j;
				continue;
			}

			out += escapeHtml(ch);
			i += 1;
		}
		return out;
	}

	function codeSheet(title, code, id) {
		rawCodeMap.set(id, code);
		return `
			<div class="code-sheet">
				<div class="code-sheet-bar">
					<span class="code-lang-tag"><span class="lang-pill">Luau</span><span>${escapeHtml(title)}</span></span>
					<button class="ios-pill-btn ios-pill-tint" style="padding:3px 10px;font-size:11.5px;" type="button" data-copy-id="${escapeHtml(id)}">Copy</button>
				</div>
				<pre><code id="${escapeHtml(id)}">${highlightLuau(code)}</code></pre>
			</div>
		`;
	}

	function renderMainContent(fw) {
		const { section, sub, filter } = state.route;
		docMain.scrollTop = 0;
		compactNavBar.classList.remove("scrolled");

		let eyebrow = fw.name;
		let title = "Overview";
		let html = "";

		if (section === "overview") {
			title = fw.name;
			eyebrow = `${fw.categoryLabel} • ${fw.version}`;
			html = renderOverviewPage(fw);
		} else if (section === "getting-started") {
			title = sub === "options" ? "Init Options" : "Getting Started";
			eyebrow = `${fw.name} • Setup`;
			html = renderGettingStartedPage(fw, sub);
		} else if (section === "api") {
			const subTitles = {
				library: "Library API",
				window: "Window API",
				tab: "Tab & Section API",
				config: "Config Management",
			};
			title = sub ? subTitles[sub] || "API Reference" : "API Reference";
			eyebrow = `${fw.name} • Reference`;
			html = renderApiPage(fw, sub);
		} else if (section === "elements") {
			if (filter === "notify-keybind") {
				title = "Notifications & Keybinds";
				eyebrow = `${fw.name} • Guided Selection`;
				html = renderNotifyKeybindView(fw);
			} else if (sub) {
				const el = fw.elements.find((e) => e.id === sub) || fw.elements[0];
				title = el.title;
				eyebrow = `${fw.name} • UI Elements`;
				html = renderSingleElementPage(fw, el);
			} else {
				title = "UI Elements";
				eyebrow = `${fw.name} • Components`;
				html = renderElementsIndexPage(fw);
			}
		} else if (section === "sample") {
			title = fw.sampleFilename;
			eyebrow = `${fw.name} • Full Template`;
			html = renderSamplePage(fw);
		} else {
			title = fw.name;
			html = renderOverviewPage(fw);
		}

		renderTopSegments(fw);

		pageEyebrow.textContent = eyebrow;
		largeTitle.textContent = title;
		compactTitle.textContent = title;
		compactBreadcrumb.textContent = `${fw.name} / ${title}`;
		pageBody.innerHTML = html;

		// Re-trigger gentle entry transition
		pageBody.style.animation = "none";
		void pageBody.offsetWidth;
		pageBody.style.animation = "";

		bindPageInteractions(fw);
	}

	function renderTopSegments(fw) {
		const { section } = state.route;
		const items = [
			{ label: "Overview", route: buildHash(fw.id, "overview"), key: "overview" },
			{ label: "Getting Started", route: buildHash(fw.id, "getting-started"), key: "getting-started" },
			{ label: "API Reference", route: buildHash(fw.id, "api"), key: "api" },
			{ label: "UI Elements", route: buildHash(fw.id, "elements"), key: "elements" },
			{ label: "Full Sample", route: buildHash(fw.id, "sample"), key: "sample" },
		];
		topSegments.innerHTML = items
			.map(
				(it) =>
					`<button type="button" class="top-seg ${section === it.key ? "active" : ""}" data-seg="${escapeHtml(it.route)}">${escapeHtml(it.label)}</button>`
			)
			.join("");
		topSegments.querySelectorAll("[data-seg]").forEach((btn) => {
			btn.addEventListener("click", () => navigate(btn.dataset.seg));
		});
	}

	function renderOverviewPage(fw) {
		const sampleRunner = `loadstring(game:HttpGet("${fw.rawSampleUrl}"))()`;
		const isAlpha = /alpha/i.test(fw.version || "");
		const badgeColorClass = isAlpha ? "orange" : "blue";
		const alphaBanner = isAlpha
			? `<div class="alpha-notice">Alpha Build: Early development version. Some styling and visual parity details are still in active development.</div>`
			: "";
		return `
			<div class="overview-card">
				<div>
					<div style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:12px;">
						<span class="badge-pill ${badgeColorClass}">${escapeHtml(fw.version)}</span>
						<span class="badge-pill">${escapeHtml(fw.categoryLabel)}</span>
						<span class="badge-pill">${escapeHtml(fw.styleTag)}</span>
					</div>
					${alphaBanner}
					<p class="overview-summary">${escapeHtml(fw.tagline)}</p>
					<div class="overview-actions">
						<button type="button" class="ios-pill-btn ios-pill-solid" id="overviewDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
						<button type="button" class="ios-pill-btn ios-pill-tint" id="overviewCopyLoader">Copy Loader</button>
						<button type="button" class="ios-pill-btn ios-pill-neutral" id="overviewCopyRunner">Copy Sample</button>
					</div>
				</div>
				${fw.previewImage ? `<div class="preview-well">
					<img src="${escapeHtml(fw.previewImage)}" alt="${escapeHtml(fw.name)} preview" />
				</div>` : ""}
			</div>

			<div class="section-label">Quick Load</div>
			${codeSheet("GitHub Raw Loader", fw.initCode, "code-overview-loader")}
			${codeSheet("Run Sample Directly", sampleRunner, "code-overview-runner")}

			<div class="section-label">Explore Documentation</div>
			<div class="inset-group">
				<button type="button" class="inset-row" data-jump="${escapeHtml(buildHash(fw.id, "getting-started"))}">
					<div class="inset-row-text">
						<div class="inset-row-title">Getting Started</div>
						<div class="inset-row-sub">Quick GitHub loader setup and Init options.</div>
					</div>
					${CHEVRON_SVG}
				</button>
				<button type="button" class="inset-row" data-jump="${escapeHtml(buildHash(fw.id, "api"))}">
					<div class="inset-row-text">
						<div class="inset-row-title">API Reference</div>
						<div class="inset-row-sub">Library helpers, Window, Tabs, Overlays, and JSON Configs.</div>
					</div>
					${CHEVRON_SVG}
				</button>
				<button type="button" class="inset-row" data-jump="${escapeHtml(buildHash(fw.id, "elements"))}">
					<div class="inset-row-text">
						<div class="inset-row-title">UI Elements (${fw.elements.length})</div>
						<div class="inset-row-sub">Interactive previews and API options for every control.</div>
					</div>
					${CHEVRON_SVG}
				</button>
				<button type="button" class="inset-row" data-jump="${escapeHtml(buildHash(fw.id, "sample"))}">
					<div class="inset-row-text">
						<div class="inset-row-title">Full Sample Template</div>
						<div class="inset-row-sub">Inspect or download ${escapeHtml(fw.sampleFilename)}.</div>
					</div>
					${CHEVRON_SVG}
				</button>
			</div>
		`;
	}

	function getInitOptionExample(optName) {
		const map = {
			Title: `Title = "Valkyrie Halcyon"`,
			Subtitle: `Subtitle = "v1.0"`,
			Size: `Size = UDim2.fromOffset(540, 590)`,
			ToggleKey: `ToggleKey = Enum.KeyCode.Insert`,
			Accent: `Accent = Color3.fromRGB(220, 42, 42)`,
			AutoUnlockMouse: `AutoUnlockMouse = true`,
			Watermark: `Watermark = true`,
			KeybindList: `KeybindList = false`,
			Spectators: `Spectators = false`,
			ConfigFolder: `ConfigFolder = "ValkyrieHalcyon"`,
			Theme: `Theme = { Accent = Color3.fromRGB(220, 42, 42) }`,
		};
		return map[optName] || "";
	}

	function renderGettingStartedPage(fw, sub) {
		const sampleRunner = `loadstring(game:HttpGet("${fw.rawSampleUrl}"))()`;
		const fullInitExample = `local Halcyon = loadstring(game:HttpGet("${fw.rawMainUrl}"))()

local Window = Halcyon:Init({
\tTitle = "${fw.name}",
\tSubtitle = "v1.0",
\tSize = UDim2.fromOffset(540, 590),
\tToggleKey = Enum.KeyCode.Insert,
\tAccent = Color3.fromRGB(220, 42, 42),
\tConfigFolder = "ValkyrieHalcyon",
\tAutoUnlockMouse = true,
\tWatermark = true,
\tSpectators = false,
})`;

		if (sub === "options") {
			return `
				<div class="info-card">
					<h3 class="info-card-title">How <code>Init(options)</code> works</h3>
					<p class="info-card-text">
						Call <code>Halcyon:Init(options)</code> once at the top of your script. It initializes the framework, creates the window, enables mouse unlocking when open, and returns <code>Window</code>.
					</p>
				</div>

				<div class="section-label">Complete Example</div>
				${codeSheet("Recommended Init Setup", fullInitExample, "code-init-complete")}

				<div class="section-label">Every Option Explained</div>
				<div class="inset-group">
					${fw.initOptions
						.map((o) => {
							const ex = getInitOptionExample(o.name);
							return `
							<div class="api-row">
								<div>
									<div class="api-key">${escapeHtml(o.name)}</div>
									<div class="api-meta">${escapeHtml(o.type)} - default: ${escapeHtml(o.def)}</div>
								</div>
								<div class="api-desc">
									<div>${escapeHtml(o.desc)}</div>
									${ex ? `<div class="option-example"><code>${highlightLuau(ex)}</code></div>` : ""}
								</div>
							</div>`;
						})
						.join("")}
				</div>
			`;
		}

		return `
			<div class="info-card">
				<h3 class="info-card-title">Quick Start</h3>
				<p class="info-card-text">
					Load the framework from GitHub, call <code>Halcyon:Init()</code> to create <code>Window</code>, and build sections using declarative lists.
				</p>
			</div>

			<div class="section-label">Step 1: Load and Initialize</div>
			${codeSheet("Online Loader", fw.initCode, "code-gs-online")}
			${codeSheet("Run Full Sample Directly", sampleRunner, "code-gs-sample")}

			<div class="section-label">Step 2: Create Tabs, Sections, and Controls</div>
			${codeSheet("Declarative List Style", `${fw.windowApi}\n\nControls["Enabled"]:OnChanged(function(state)\n\tWindow:Notify({ Title = "Status", Content = tostring(state) })\nend)`, "code-gs-step2")}

			<div class="pager-row">
				<div></div>
				<div>
					<button type="button" class="ios-pill-btn ios-pill-tint" data-jump="${escapeHtml(buildHash(fw.id, "getting-started", "options"))}">Next: Init Options</button>
				</div>
			</div>
		`;
	}

	function renderApiPage(fw, sub) {
		const configMethods = fw.libraryMethods.filter((m) => isConfigMethod(m.name));
		const coreLibMethods = fw.libraryMethods.filter((m) => !isConfigMethod(m.name));
		const windowMethods = fw.windowMethods.filter((m) => !m.name.startsWith("Tab:") && !m.name.startsWith("Section:"));
		const tabMethods = fw.windowMethods.filter((m) => m.name.startsWith("Tab:") || m.name.startsWith("Section:"));

		const configExample = `Window:SaveConfig("legit")
Window:LoadConfig("legit")
Window:SetAutoload("legit")
Window:LoadAutoload()`;

		const libraryExample = `Halcyon:Loading({
\tTitle = "Valkyrie Halcyon",
\tSubtitle = "v1.0",
\tAccent = Color3.fromRGB(220, 42, 42),
\tSteps = {
\t\t{ Text = "Initializing core services...", Duration = 0.75 },
\t\t{ Text = "Loading UI components...", Duration = 0.85 },
\t\t{ Text = "Applying theme and overlays...", Duration = 0.75 },
\t\t{ Text = "Finalizing interface...", Duration = 0.65 },
\t},
})

Window:Notify({
\tTitle = "Valkyrie Halcyon",
\tContent = "Settings applied.",
\tType = "Success",
\tDuration = 3,
})

Window:SetWatermarkVisible(true)
Window:SetWatermarkText("Valkyrie | 60 fps")
Window:SetSpectatorsVisible(true)
Window:SetSpectators({ "PlayerOne", "SpectatorTwo" })
Window:SetAccent(Color3.fromRGB(10, 132, 255))`;

		const renderGroup = (label, rows) => `
			<div class="section-label">${escapeHtml(label)}</div>
			<div class="inset-group">
				${rows
					.map(
						(r) => `
					<div class="api-row">
						<div class="api-key">${highlightLuau(r.name)}</div>
						<div class="api-desc">${escapeHtml(r.desc)}</div>
					</div>`
					)
					.join("")}
			</div>
		`;

		if (sub === "config") {
			return `
				<div class="filter-banner">
					<span>Showing Config saving and loading methods</span>
					<button type="button" class="ios-pill-btn ios-pill-neutral" style="padding:4px 10px;font-size:12px;" data-jump="${escapeHtml(buildHash(fw.id, "api"))}">Show all API</button>
				</div>
				<div class="info-card">
					<h3 class="info-card-title">JSON Config System</h3>
					<p class="info-card-text">Every control value is saved automatically to JSON inside <code>workspace/&lt;ConfigFolder&gt;/configs/</code>.</p>
				</div>
				${codeSheet("Config Example", configExample, "code-api-config")}
				${renderGroup("Config Methods", configMethods)}
			`;
		}
		if (sub === "library") {
			return `
				<div class="info-card">
					<h3 class="info-card-title">Window Utilities, Overlays and Spectators</h3>
					<p class="info-card-text">Trigger notifications, toggle Watermark, Keybinds, and Spectators overlays, change accent colors live, or unload the UI cleanly.</p>
				</div>
				${codeSheet("Overlays and Notifications", libraryExample, "code-api-library")}
				${renderGroup("Notifications, Overlays and Theme", coreLibMethods)}
			`;
		}
		if (sub === "window") {
			return `
				<div class="info-card">
					<h3 class="info-card-title">Window Management</h3>
					<p class="info-card-text">Control window visibility, Insert toggle keybind, title, and automatic mouse unlock.</p>
				</div>
				${codeSheet("Window and Section Setup", fw.windowApi, "code-api-window")}
				${renderGroup("Window Methods", windowMethods)}
			`;
		}
		if (sub === "tab") {
			return `
				<div class="info-card">
					<h3 class="info-card-title">Tabs, Sections and Lists</h3>
					<p class="info-card-text">Each tab splits into Left and Right scrollable columns. Use <code>Section:AddList</code> to create controls cleanly in one table.</p>
				</div>
				${codeSheet("Tabs and Section:AddList", fw.windowApi, "code-api-tab")}
				${renderGroup("Tab and Section Methods", tabMethods)}
			`;
		}

		return `
			<div class="section-label">Overlays and Notifications Example</div>
			${codeSheet("Overlays and Notifications", libraryExample, "code-api-all-lib")}
			${renderGroup("Notifications, Overlays and Theme", coreLibMethods)}

			<div class="section-label">Config Example</div>
			${codeSheet("Config Save / Load", configExample, "code-api-all-cfg")}
			${renderGroup("Config Management", configMethods)}

			<div class="section-label">Window and Section Setup</div>
			${codeSheet("Window, Tabs and Sections", fw.windowApi, "code-api-all-win")}
			${renderGroup("Window and Tab Methods", fw.windowMethods)}
		`;
	}

	function renderElementsIndexPage(fw) {
		return `
			<div class="section-label">Select an Element</div>
			<div class="inset-group">
				${fw.elements
					.map(
						(el) => `
					<button type="button" class="inset-row" data-jump="${escapeHtml(buildHash(fw.id, "elements", el.id))}">
						<div class="inset-row-text">
							<div class="inset-row-title">${escapeHtml(el.title)} <span class="badge-pill" style="margin-left:6px;">${escapeHtml(el.group)}</span></div>
							<div class="inset-row-sub"><code>${escapeHtml(el.method)}</code> - ${escapeHtml(el.summary)}</div>
						</div>
						${CHEVRON_SVG}
					</button>`
					)
					.join("")}
			</div>
		`;
	}

	function renderNotifyKeybindView(fw) {
		const keybindEl = fw.elements.find((e) => e.id === "keybind");
		const notifyMethod = fw.libraryMethods.filter((m) => m.name.includes("Notify") || m.name.includes("KeybindList"));

		return `
			<div class="filter-banner">
				<span>Filtered to Notifications &amp; Keybinds</span>
				<button type="button" class="ios-pill-btn ios-pill-neutral" style="padding:4px 10px;font-size:12px;" data-jump="${escapeHtml(buildHash(fw.id, "elements"))}">All Elements</button>
			</div>

			<div class="section-label">Notifications &amp; Keybind List</div>
			<div class="inset-group">
				${notifyMethod
					.map(
						(r) => `
					<div class="api-row">
						<div class="api-key">${escapeHtml(r.name)}</div>
						<div class="api-desc">${escapeHtml(r.desc)}</div>
					</div>`
					)
					.join("")}
			</div>
			${codeSheet("Window:Notify Example", `Window:Notify({\n\tTitle = "Valkyrie Halcyon",\n\tContent = "Keybind triggered!",\n\tType = "Success",\n\tDuration = 3,\n})`, "code-notify-example")}

			${keybindEl ? renderSingleElementPage(fw, keybindEl, true) : ""}
		`;
	}

	function renderSingleElementPage(fw, el, hidePager) {
		const idx = fw.elements.findIndex((e) => e.id === el.id);
		const prevEl = idx > 0 ? fw.elements[idx - 1] : null;
		const nextEl = idx >= 0 && idx < fw.elements.length - 1 ? fw.elements[idx + 1] : null;

		return `
			<p class="overview-summary" style="margin-bottom:18px;"><code>${escapeHtml(el.method)}</code> - ${escapeHtml(el.summary)}</p>

			<div class="section-label">Interactive Preview</div>
			${demoMarkup(el)}

			<div class="section-label">Usage</div>
			${codeSheet(el.method, el.code, `code-el-${el.id}`)}

			<div class="section-label">Options</div>
			<div class="inset-group">
				${el.options
					.map(
						(o) => `
					<div class="api-row">
						<div>
							<div class="api-key">${escapeHtml(o.name)}</div>
							<div class="api-meta">${escapeHtml(o.type)} • default: ${escapeHtml(o.def)}</div>
						</div>
						<div class="api-desc">${escapeHtml(o.desc)}</div>
					</div>`
					)
					.join("")}
			</div>

			${!hidePager ? `
				<div class="pager-row">
					<div>
						${prevEl ? `<button type="button" class="ios-pill-btn ios-pill-neutral" data-jump="${escapeHtml(buildHash(fw.id, "elements", prevEl.id))}">Previous: ${escapeHtml(prevEl.title)}</button>` : ""}
					</div>
					<div>
						${nextEl ? `<button type="button" class="ios-pill-btn ios-pill-tint" data-jump="${escapeHtml(buildHash(fw.id, "elements", nextEl.id))}">Next: ${escapeHtml(nextEl.title)}</button>` : ""}
					</div>
				</div>
			` : ""}
		`;
	}

	function renderSamplePage(fw) {
		const liveCode = fw._liveSampleCode || fw.sampleCode;
		return `
			<div class="overview-actions" style="margin-bottom:14px;">
				<button type="button" class="ios-pill-btn ios-pill-solid" id="samplePageDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
				<button type="button" class="ios-pill-btn ios-pill-tint" id="samplePageCopyRunner">Copy HttpGet Runner</button>
			</div>
			${codeSheet(`Samples/${fw.sampleFilename} (Live from GitHub)`, liveCode, "code-full-sample")}
		`;
	}

	function demoMarkup(el) {
		switch (el.demoType) {
			case "toggle":
				return `
					<div class="demo-card">
						<div class="demo-row">
							<span>Feature Enabled</span>
							<button type="button" class="ios-switch on" data-demo="switch" aria-pressed="true" aria-label="Feature Enabled"></button>
						</div>
					</div>`;
			case "button":
				return `
					<div class="demo-card">
						<div style="display:flex;gap:10px;flex-wrap:wrap;">
							<button type="button" class="ios-pill-btn ios-pill-solid" data-demo="btn-a">Run Action</button>
							<button type="button" class="ios-pill-btn ios-pill-neutral" data-demo="btn-b">Reset</button>
						</div>
					</div>`;
			case "slider":
				return `
					<div class="demo-card">
						<div style="display:flex;justify-content:space-between;margin-bottom:8px;font-size:14px;">
							<span>Speed Multiplier</span>
							<span data-demo="slider-val" style="color:var(--blue);font-weight:600;font-variant-numeric:tabular-nums;">1.0x</span>
						</div>
						<input class="ios-range" type="range" min="0.1" max="5" step="0.1" value="1.0" data-demo="slider" />
					</div>`;
			case "dropdown":
				return `
					<div class="demo-card">
						<select class="ios-select" aria-label="Target Mode">
							<option>Closest</option>
							<option>Lowest HP</option>
							<option>Crosshair</option>
							<option>Random</option>
						</select>
					</div>`;
			case "keybind":
				return `
					<div class="demo-card">
						<div class="demo-row">
							<span>Quick Bind</span>
							<button type="button" class="ios-pill-btn ios-pill-neutral" data-demo="keybind">[F]</button>
						</div>
					</div>`;
			case "textbox":
				return `
					<div class="demo-card">
						<input class="ios-input" type="text" placeholder="Enter custom label..." />
					</div>`;
			case "colorpicker":
				return `
					<div class="demo-card">
						<div class="demo-row">
							<span>Theme Accent</span>
							<input class="ios-color-well" type="color" value="#0a84ff" data-demo="color" aria-label="Theme Accent" />
						</div>
					</div>`;
			default:
				return `
					<div class="demo-card">
						<div style="font-weight:600;margin-bottom:4px;">Status: Ready</div>
						<div style="font-size:13px;color:var(--text-secondary);">Press Insert to toggle menu.</div>
					</div>`;
		}
	}

	function bindPageInteractions(fw) {
		const sampleRunner = `loadstring(game:HttpGet("${fw.rawSampleUrl}"))()`;

		pageBody.querySelectorAll("[data-jump]").forEach((btn) => {
			btn.addEventListener("click", () => navigate(btn.dataset.jump));
		});

		pageBody.querySelectorAll("[data-copy-id]").forEach((btn) => {
			btn.addEventListener("click", () => {
				const id = btn.dataset.copyId;
				const raw = rawCodeMap.get(id);
				if (raw !== undefined) {
					copyText(raw, "Luau code");
					return;
				}
				const node = document.getElementById(id);
				if (node) copyText(node.textContent, "Luau code");
			});
		});

		const ovDl = document.getElementById("overviewDownloadBtn");
		if (ovDl) ovDl.addEventListener("click", () => downloadSample(fw));
		const ovLoader = document.getElementById("overviewCopyLoader");
		if (ovLoader) ovLoader.addEventListener("click", () => copyText(fw.initCode, "loader"));
		const ovRunner = document.getElementById("overviewCopyRunner");
		if (ovRunner) ovRunner.addEventListener("click", () => copyText(sampleRunner, "sample runner"));

		const spDl = document.getElementById("samplePageDownloadBtn");
		if (spDl) spDl.addEventListener("click", () => downloadSample(fw));
		const spRunner = document.getElementById("samplePageCopyRunner");
		if (spRunner) spRunner.addEventListener("click", () => copyText(sampleRunner, "sample runner"));

		// Interactive element demos
		pageBody.querySelectorAll('[data-demo="switch"]').forEach((sw) => {
			sw.addEventListener("click", () => {
				const isOn = sw.classList.toggle("on");
				sw.setAttribute("aria-pressed", String(isOn));
			});
		});
		pageBody.querySelectorAll('[data-demo="btn-a"]').forEach((b) => {
			b.addEventListener("click", () => showToast("Action executed"));
		});
		pageBody.querySelectorAll('[data-demo="btn-b"]').forEach((b) => {
			b.addEventListener("click", () => showToast("Values reset"));
		});
		pageBody.querySelectorAll('[data-demo="slider"]').forEach((slider) => {
			const valEl = pageBody.querySelector('[data-demo="slider-val"]');
			slider.addEventListener("input", () => {
				if (valEl) valEl.textContent = `${Number(slider.value).toFixed(1)}x`;
			});
		});
		pageBody.querySelectorAll('[data-demo="keybind"]').forEach((btn) => {
			btn.addEventListener("click", () => {
				btn.textContent = "[...]";
				const onKey = (e) => {
					e.preventDefault();
					btn.textContent = e.key === "Escape" || e.key === "Backspace" ? "[None]" : `[${e.key.toUpperCase()}]`;
				};
				window.addEventListener("keydown", onKey, { once: true });
			});
		});
		pageBody.querySelectorAll('[data-demo="color"]').forEach((picker) => {
			picker.addEventListener("input", () => {
				htmlEl.style.setProperty("--blue", picker.value);
			});
		});
	}

	// ── Sidebar Search & Mobile Sheet ────────────────────────
	function closeMobileSidebar() {
		docsShell.classList.remove("sidebar-open");
	}

	mobileMenuBtn.addEventListener("click", () => {
		docsShell.classList.toggle("sidebar-open");
	});

	sidebarBackdrop.addEventListener("click", closeMobileSidebar);

	searchInput.addEventListener("focus", () => {
		searchWrap.classList.add("focused");
	});

	searchInput.addEventListener("blur", () => {
		if (!searchInput.value) {
			searchWrap.classList.remove("focused");
		}
	});

	searchInput.addEventListener("input", () => {
		state.searchQuery = searchInput.value;
		searchClearBtn.classList.toggle("hidden", !state.searchQuery);
		renderSidebar(getFramework(state.route.fwId));
	});

	searchClearBtn.addEventListener("click", () => {
		searchInput.value = "";
		state.searchQuery = "";
		searchClearBtn.classList.add("hidden");
		searchInput.focus();
		renderSidebar(getFramework(state.route.fwId));
	});

	searchCancelBtn.addEventListener("click", () => {
		searchInput.value = "";
		state.searchQuery = "";
		searchClearBtn.classList.add("hidden");
		searchWrap.classList.remove("focused");
		searchInput.blur();
		renderSidebar(getFramework(state.route.fwId));
	});

	window.addEventListener("keydown", (e) => {
		if (e.key === "/" && !docsShell.classList.contains("hidden")) {
			const tag = document.activeElement?.tagName;
			if (tag !== "INPUT" && tag !== "TEXTAREA") {
				e.preventDefault();
				docsShell.classList.add("sidebar-open");
				searchInput.focus();
			}
		} else if (e.key === "Escape" && document.activeElement === searchInput) {
			searchInput.value = "";
			state.searchQuery = "";
			searchClearBtn.classList.add("hidden");
			searchWrap.classList.remove("focused");
			searchInput.blur();
			renderSidebar(getFramework(state.route.fwId));
		}
	});

	// Collapsing Large Title Bar on Scroll
	docMain.addEventListener("scroll", () => {
		compactNavBar.classList.toggle("scrolled", docMain.scrollTop > 36);
	});

	// Topbar Download Sample & Sidebar Guide
	downloadSampleBtn.addEventListener("click", () => {
		downloadSample(getFramework(state.route.fwId));
	});

	restartGuideBtn.addEventListener("click", () => {
		state.step = 1;
		navigate("#/start");
	});

	// Theme Persistence (ONLY localStorage usage)
	function applyTheme(mode) {
		htmlEl.setAttribute("data-theme", mode);
		localStorage.setItem("valkyrie_theme", mode);
		if (mode === "light") {
			themeIconWrap.innerHTML = MOON_SVG;
			themeToggleLabel.textContent = "Dark";
		} else {
			themeIconWrap.innerHTML = SUN_SVG;
			themeToggleLabel.textContent = "Light";
		}
	}

	themeToggleBtn.addEventListener("click", () => {
		const cur = htmlEl.getAttribute("data-theme") || "dark";
		applyTheme(cur === "dark" ? "light" : "dark");
	});

	const savedTheme = localStorage.getItem("valkyrie_theme");
	applyTheme(savedTheme === "light" ? "light" : "dark");

	window.addEventListener("hashchange", handleHashChange);
	handleHashChange();
})();
