(function () {
	const categories = window.VALKYRIE_CATEGORIES || [];
	const frameworks = window.VALKYRIE_FRAMEWORKS || [];

	const htmlEl = document.documentElement;
	const fwCategoryControl = document.getElementById("fwCategoryControl");
	const frameworkGrid = document.getElementById("frameworkGrid");
	const contentEl = document.getElementById("frameworkContent");
	const searchEl = document.getElementById("searchInput");
	const toastEl = document.getElementById("toast");
	const topDownloadBtn = document.getElementById("downloadSampleTop");
	const themeToggleBtn = document.getElementById("themeToggle");
	const themeIconEl = document.getElementById("themeIcon");
	const themeLabelEl = document.getElementById("themeLabel");

	const DOC_TABS = [
		{ id: "overview", label: "Overview" },
		{ id: "api", label: "API Reference" },
		{ id: "elements", label: "UI Elements" },
		{ id: "sample", label: "Full Sample" },
	];

	let activeFwCategory = "all";
	let activeFramework = frameworks[0];
	let activeDocTab = "overview";
	let activeElementId = "all";
	let toastTimer = null;

	function showToast(msg) {
		toastEl.textContent = msg;
		toastEl.classList.add("show");
		clearTimeout(toastTimer);
		toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2200);
	}

	function escapeHtml(str) {
		return String(str)
			.replace(/&/g, "&amp;")
			.replace(/</g, "&lt;")
			.replace(/>/g, "&gt;")
			.replace(/"/g, "&quot;");
	}

	function copyText(text, label) {
		if (navigator.clipboard && navigator.clipboard.writeText) {
			navigator.clipboard.writeText(text).then(
				() => showToast(`Copied ${label || "to clipboard"}`),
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
			showToast(`Copied ${label || "to clipboard"}`);
		} catch (_) {
			showToast("Copy failed");
		}
		ta.remove();
	}

	function downloadSample(fw) {
		if (!fw) return;
		const blob = new Blob([fw.sampleCode], { type: "text/plain;charset=utf-8" });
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

	function codeSheet(title, code, id) {
		return `
			<div class="code-sheet">
				<div class="code-sheet-bar">
					<span>${escapeHtml(title)}</span>
					<button class="copy-pill" type="button" data-copy-id="${escapeHtml(id)}">Copy</button>
				</div>
				<pre><code id="${escapeHtml(id)}">${escapeHtml(code)}</code></pre>
			</div>
		`;
	}

	function renderOptionRows(rows) {
		return `
			<div class="ios-list">
				${rows
					.map(
						(r) => `
					<div class="ios-list-row">
						<div>
							<div class="ios-row-key">${escapeHtml(r.name)}</div>
							<div class="ios-row-meta">${escapeHtml(r.type)} • default: ${escapeHtml(r.def)}</div>
						</div>
						<div class="ios-row-desc">${escapeHtml(r.desc)}</div>
					</div>`
					)
					.join("")}
			</div>
		`;
	}

	function renderMethodRows(rows) {
		return `
			<div class="ios-list">
				${rows
					.map(
						(r) => `
					<div class="ios-list-row">
						<div class="ios-row-key">${escapeHtml(r.name)}</div>
						<div class="ios-row-desc">${escapeHtml(r.desc)}</div>
					</div>`
					)
					.join("")}
			</div>
		`;
	}

	function demoMarkup(el) {
		switch (el.demoType) {
			case "toggle":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<div class="ios-switch-row" data-demo="switch-row">
							<span>Feature Enabled</span>
							<span class="ios-switch on" data-demo="switch"></span>
						</div>
					</div>`;
			case "button":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<div style="display:flex;gap:8px;flex-wrap:wrap;">
							<button class="ios-btn ios-btn-primary" type="button" data-demo="btn-a">Run Action</button>
							<button class="ios-btn ios-btn-glass" type="button" data-demo="btn-b">Reset</button>
						</div>
					</div>`;
			case "slider":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<div style="display:flex;justify-content:space-between;margin-bottom:8px;font-size:13px;">
							<span>Speed Multiplier</span>
							<span data-demo="slider-val" style="color:var(--blue);font-weight:600;">1.0x</span>
						</div>
						<input class="ios-range" type="range" min="0.1" max="5" step="0.1" value="1.0" data-demo="slider" />
					</div>`;
			case "dropdown":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<select class="ios-demo-select">
							<option>Closest</option>
							<option>Lowest HP</option>
							<option>Crosshair</option>
						</select>
					</div>`;
			case "keybind":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<div style="display:flex;justify-content:space-between;align-items:center;">
							<span>Quick Bind</span>
							<button class="ios-btn ios-btn-glass" type="button" data-demo="keybind">[F]</button>
						</div>
					</div>`;
			case "textbox":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<input class="ios-demo-input" type="text" placeholder="Enter custom label..." />
					</div>`;
			case "colorpicker":
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<div style="display:flex;justify-content:space-between;align-items:center;">
							<span>Accent Color</span>
							<input class="ios-color-well" type="color" value="#0a84ff" data-demo="color" />
						</div>
					</div>`;
			default:
				return `
					<div class="ios-demo-box">
						<div class="ios-demo-label">Interactive Preview</div>
						<div style="font-size:13px;font-weight:600;">Status: Ready</div>
						<div style="font-size:12px;color:var(--text-secondary);margin-top:4px;">Press RightShift to toggle menu.</div>
					</div>`;
		}
	}

	function getFilteredFrameworks() {
		if (activeFwCategory === "all") return frameworks;
		return frameworks.filter((f) => f.category === activeFwCategory);
	}

	function renderFrameworkHub() {
		fwCategoryControl.innerHTML = categories
			.map((cat) => {
				const count =
					cat.id === "all"
						? frameworks.length
						: frameworks.filter((f) => f.category === cat.id).length;
				return `
					<button type="button" class="seg-btn ${cat.id === activeFwCategory ? "active" : ""}" data-cat-id="${escapeHtml(cat.id)}">
						<span>${escapeHtml(cat.label)}</span>
						<span class="seg-count">${count}</span>
					</button>`;
			})
			.join("");

		fwCategoryControl.querySelectorAll("[data-cat-id]").forEach((btn) => {
			btn.addEventListener("click", () => {
				activeFwCategory = btn.dataset.catId;
				const visible = getFilteredFrameworks();
				if (visible.length > 0 && !visible.some((f) => f.id === activeFramework?.id)) {
					activeFramework = visible[0];
				}
				renderFrameworkHub();
				renderFrameworkDocs(activeFramework);
			});
		});

		const list = getFilteredFrameworks();
		if (list.length === 0) {
			frameworkGrid.innerHTML = `
				<div class="empty-card">
					No frameworks published in this category yet. More Valkyrie UI styles coming soon.
				</div>`;
			return;
		}

		frameworkGrid.innerHTML = list
			.map(
				(fw) => `
				<button type="button" class="fw-card ${activeFramework && fw.id === activeFramework.id ? "active" : ""}" data-fw-id="${escapeHtml(fw.id)}">
					<div class="fw-card-head">
						<span class="fw-card-name">${escapeHtml(fw.name)}</span>
						<span class="fw-pill">${escapeHtml(fw.version)}</span>
					</div>
					<div class="fw-card-sub">${escapeHtml(fw.categoryLabel)} • ${escapeHtml(fw.styleTag)}</div>
				</button>`
			)
			.join("");

		frameworkGrid.querySelectorAll("[data-fw-id]").forEach((btn) => {
			btn.addEventListener("click", () => {
				const found = frameworks.find((f) => f.id === btn.dataset.fwId);
				if (!found) return;
				activeFramework = found;
				renderFrameworkHub();
				renderFrameworkDocs(activeFramework);
			});
		});
	}

	function renderFrameworkDocs(fw) {
		if (!fw) {
			contentEl.innerHTML = "";
			return;
		}

		const sampleLoadSnippet = `loadstring(game:HttpGet("${fw.rawSampleUrl}"))()`;

		contentEl.innerHTML = `
			<div class="showcase-card">
				<div>
					<h2>${escapeHtml(fw.name)}</h2>
					<div class="pill-row">
						<span class="fw-pill" style="background:var(--blue-soft);color:var(--blue);">${escapeHtml(fw.version)}</span>
						<span class="fw-pill">${escapeHtml(fw.categoryLabel)}</span>
						<span class="fw-pill">${escapeHtml(fw.styleTag)}</span>
					</div>
					<p class="showcase-desc">${escapeHtml(fw.tagline)}</p>
					<div class="action-row">
						<button type="button" class="ios-btn ios-btn-primary" id="heroDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
						<button type="button" class="ios-btn ios-btn-glass" id="heroCopyLoader">Copy Loader</button>
						<button type="button" class="ios-btn ios-btn-glass" id="heroCopySample">Copy Sample Runner</button>
					</div>
					${codeSheet("Load Framework (GitHub Raw)", fw.initCode, "code-hero-loader")}
				</div>
				<div class="preview-frame">
					<img src="${escapeHtml(fw.previewImage)}" alt="${escapeHtml(fw.name)} preview" />
				</div>
			</div>

			<div class="doc-nav-wrap">
				<div class="segmented-control" role="tablist" aria-label="Documentation Sections">
					${DOC_TABS.map(
						(t) =>
							`<button type="button" class="seg-btn ${t.id === activeDocTab ? "active" : ""}" data-doc-tab="${escapeHtml(t.id)}">${escapeHtml(t.label)}</button>`
					).join("")}
				</div>
			</div>

			<!-- Tab: Overview -->
			<div class="doc-panel" data-doc-panel="overview">
				<div class="group-card searchable" data-search="init initialization online httpget local loadfile options">
					<h3 class="group-title">Quick Start &amp; Initialization</h3>
					<p class="group-sub">Supports both GitHub <code>HttpGet</code> and local <code>loadfile</code> automatically.</p>
					${codeSheet("Run Sample Directly", sampleLoadSnippet, "code-sample-runner")}
					${codeSheet("Local Development (Potassium Workspace)", fw.localInitCode, "code-local-init")}
					${renderOptionRows(fw.initOptions)}
				</div>
			</div>

			<!-- Tab: API Reference -->
			<div class="doc-panel" data-doc-panel="api">
				<div class="group-card searchable" data-search="library api notify watermark keybind list accent config save load unload">
					<h3 class="group-title">Library, Overlays &amp; Configs</h3>
					<p class="group-sub">Global helpers returned by <code>Halcyon.Init()</code>.</p>
					${renderMethodRows(fw.libraryMethods)}
				</div>

				<div class="group-card searchable" data-search="window tab section addtab addleftsection addrightsection">
					<h3 class="group-title">Window, Tabs &amp; Sections</h3>
					<p class="group-sub">Layout hierarchy inside each window.</p>
					${codeSheet("Window & Section Setup", fw.windowApi, "code-window-api")}
					${renderMethodRows(fw.windowMethods)}
				</div>
			</div>

			<!-- Tab: UI Elements -->
			<div class="doc-panel" data-doc-panel="elements">
				<div class="element-pills">
					<button type="button" class="seg-btn ${activeElementId === "all" ? "active" : ""}" data-el-filter="all">All Elements</button>
					${fw.elements
						.map(
							(el) =>
								`<button type="button" class="seg-btn ${activeElementId === el.id ? "active" : ""}" data-el-filter="${escapeHtml(el.id)}">${escapeHtml(el.title)}</button>`
						)
						.join("")}
				</div>

				${fw.elements
					.map(
						(el) => `
						<div class="group-card searchable" data-el-card="${escapeHtml(el.id)}" data-search="${escapeHtml(el.group + " " + el.title + " " + el.method + " " + el.summary)}">
							<h3 class="group-title">${escapeHtml(el.title)} <span class="fw-pill">${escapeHtml(el.group)}</span></h3>
							<p class="group-sub"><code>${escapeHtml(el.method)}</code> — ${escapeHtml(el.summary)}</p>
							<div class="element-split">
								<div>
									${codeSheet(el.method, el.code, `code-el-${el.id}`)}
									${renderOptionRows(el.options)}
								</div>
								<div>${demoMarkup(el)}</div>
							</div>
						</div>`
					)
					.join("")}
			</div>

			<!-- Tab: Full Sample -->
			<div class="doc-panel" data-doc-panel="sample">
				<div class="group-card searchable" data-search="sample template full script ${escapeHtml(fw.sampleFilename)}">
					<div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:10px;">
						<div>
							<h3 class="group-title" style="margin:0;">${escapeHtml(fw.sampleFilename)}</h3>
							<p class="group-sub" style="margin:4px 0 0;">Complete starter template connected to GitHub.</p>
						</div>
						<button type="button" class="ios-btn ios-btn-primary" id="sampleDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
					</div>
					${codeSheet(`Samples/${fw.sampleFilename}`, fw.sampleCode, "code-full-sample")}
				</div>
			</div>
		`;

		bindContentHandlers(fw, sampleLoadSnippet);
		applyFilters();
	}

	function bindContentHandlers(fw, sampleLoadSnippet) {
		document.getElementById("heroDownloadBtn").addEventListener("click", () => downloadSample(fw));
		document.getElementById("sampleDownloadBtn").addEventListener("click", () => downloadSample(fw));
		document.getElementById("heroCopyLoader").addEventListener("click", () => copyText(fw.initCode, "loader"));
		document.getElementById("heroCopySample").addEventListener("click", () => copyText(sampleLoadSnippet, "sample runner"));

		contentEl.querySelectorAll("[data-doc-tab]").forEach((btn) => {
			btn.addEventListener("click", () => {
				activeDocTab = btn.dataset.docTab;
				contentEl.querySelectorAll("[data-doc-tab]").forEach((b) => {
					b.classList.toggle("active", b.dataset.docTab === activeDocTab);
				});
				applyFilters();
			});
		});

		contentEl.querySelectorAll("[data-el-filter]").forEach((btn) => {
			btn.addEventListener("click", () => {
				activeElementId = btn.dataset.elFilter;
				contentEl.querySelectorAll("[data-el-filter]").forEach((b) => {
					b.classList.toggle("active", b.dataset.elFilter === activeElementId);
				});
				applyFilters();
			});
		});

		contentEl.querySelectorAll("[data-copy-id]").forEach((btn) => {
			btn.addEventListener("click", () => {
				const codeNode = document.getElementById(btn.dataset.copyId);
				if (codeNode) copyText(codeNode.textContent, "code");
			});
		});

		// Interactive demos
		contentEl.querySelectorAll('[data-demo="switch-row"]').forEach((row) => {
			const sw = row.querySelector('[data-demo="switch"]');
			row.addEventListener("click", () => sw.classList.toggle("on"));
		});
		contentEl.querySelectorAll('[data-demo="btn-a"]').forEach((el) => {
			el.addEventListener("click", () => showToast("Action executed"));
		});
		contentEl.querySelectorAll('[data-demo="btn-b"]').forEach((el) => {
			el.addEventListener("click", () => showToast("Values reset"));
		});
		contentEl.querySelectorAll('[data-demo="slider"]').forEach((slider) => {
			const lbl = slider.parentElement.querySelector('[data-demo="slider-val"]');
			slider.addEventListener("input", () => {
				lbl.textContent = `${Number(slider.value).toFixed(1)}x`;
			});
		});
		contentEl.querySelectorAll('[data-demo="keybind"]').forEach((btn) => {
			btn.addEventListener("click", () => {
				btn.textContent = "[...]";
				const onKey = (e) => {
					e.preventDefault();
					btn.textContent = e.key === "Escape" || e.key === "Backspace" ? "[None]" : `[${e.key.toUpperCase()}]`;
				};
				window.addEventListener("keydown", onKey, { once: true });
			});
		});
		contentEl.querySelectorAll('[data-demo="color"]').forEach((picker) => {
			picker.addEventListener("input", () => {
				htmlEl.style.setProperty("--blue", picker.value);
			});
		});
	}

	function applyFilters() {
		const q = searchEl.value.trim().toLowerCase();

		contentEl.querySelectorAll("[data-doc-panel]").forEach((panel) => {
			const visible = q ? true : panel.dataset.docPanel === activeDocTab;
			panel.classList.toggle("hidden-item", !visible);
		});

		contentEl.querySelectorAll(".searchable").forEach((card) => {
			const elCardId = card.dataset.elCard;
			const elMatch = !elCardId || q || activeElementId === "all" || elCardId === activeElementId;
			if (!q) {
				card.classList.toggle("hidden-item", !elMatch);
				return;
			}
			const haystack = (card.dataset.search || "") + " " + card.textContent;
			card.classList.toggle("hidden-item", !(elMatch && haystack.toLowerCase().includes(q)));
		});
	}

	function setTheme(nextTheme) {
		htmlEl.setAttribute("data-theme", nextTheme);
		localStorage.setItem("valkyrie_theme", nextTheme);
		if (nextTheme === "light") {
			themeIconEl.textContent = "☾";
			themeLabelEl.textContent = "Dark";
		} else {
			themeIconEl.textContent = "☀";
			themeLabelEl.textContent = "Light";
		}
	}

	themeToggleBtn.addEventListener("click", () => {
		const current = htmlEl.getAttribute("data-theme") || "dark";
		setTheme(current === "dark" ? "light" : "dark");
	});

	topDownloadBtn.addEventListener("click", () => downloadSample(activeFramework));
	searchEl.addEventListener("input", applyFilters);

	window.addEventListener("keydown", (e) => {
		if (e.key === "/" && document.activeElement !== searchEl && document.activeElement.tagName !== "INPUT") {
			e.preventDefault();
			searchEl.focus();
		}
	});

	const savedTheme = localStorage.getItem("valkyrie_theme");
	if (savedTheme === "light" || savedTheme === "dark") {
		setTheme(savedTheme);
	}

	renderFrameworkHub();
	renderFrameworkDocs(activeFramework);
})();
