(function () {
	const frameworks = window.VALKYRIE_FRAMEWORKS || [];
	const selectEl = document.getElementById("frameworkSelect");
	const cardsEl = document.getElementById("frameworkCards");
	const navEl = document.getElementById("sectionNav");
	const contentEl = document.getElementById("contentRoot");
	const searchEl = document.getElementById("searchInput");
	const toastEl = document.getElementById("toast");
	const topDownloadBtn = document.getElementById("downloadSampleTop");

	let activeFramework = frameworks[0];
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
		const blob = new Blob([fw.sampleCode], { type: "text/plain;charset=utf-8" });
		const url = URL.createObjectURL(blob);
		const a = document.createElement("a");
		a.href = url;
		a.download = fw.sampleFilename || "Sample.lua";
		document.body.appendChild(a);
		a.click();
		a.remove();
		setTimeout(() => URL.revokeObjectURL(url), 500);
		showToast(`Downloading ${a.download}`);
	}

	function codeBlock(title, code, id) {
		return `
			<div class="code-wrap">
				<div class="code-bar">
					<span>${escapeHtml(title)}</span>
					<button class="copy-btn" type="button" data-copy-id="${escapeHtml(id)}">Copy</button>
				</div>
				<pre><code id="${escapeHtml(id)}">${escapeHtml(code)}</code></pre>
			</div>
		`;
	}

	function renderTable(rows, cols) {
		return `
			<div class="table-wrap">
				<table>
					<thead>
						<tr>${cols.map((c) => `<th>${escapeHtml(c.label)}</th>`).join("")}</tr>
					</thead>
					<tbody>
						${rows
							.map(
								(r) =>
									`<tr>${cols
										.map((c) => `<td>${c.code ? `<code>${escapeHtml(r[c.key])}</code>` : escapeHtml(r[c.key])}</td>`)
										.join("")}</tr>`
							)
							.join("")}
					</tbody>
				</table>
			</div>
		`;
	}

	function demoMarkup(el) {
		switch (el.demoType) {
			case "toggle":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div class="hp-toggle on" data-demo="toggle">
							<div class="hp-toggle-left">
								<span class="hp-check"></span>
								<span class="hp-lbl">Feature Enabled</span>
							</div>
							<span class="hp-key">[Q]</span>
						</div>
					</div>`;
			case "button":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div style="display:grid;grid-template-columns:1fr 1fr;gap:6px;">
							<button class="hp-btn" type="button" data-demo="btn-a">Run Action</button>
							<button class="hp-btn" type="button" data-demo="btn-b">Reset</button>
						</div>
					</div>`;
			case "slider":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div class="hp-slider-head">
							<span data-demo="slider-lbl">Speed Multiplier: 1.0x</span>
							<span style="color:#a2a2a2;">+ -</span>
						</div>
						<input class="hp-slider-track" type="range" min="0.1" max="5" step="0.1" value="1.0" data-demo="slider" />
					</div>`;
			case "dropdown":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div>Target Mode</div>
						<select class="hp-select" data-demo="dropdown">
							<option>Closest</option>
							<option>Lowest HP</option>
							<option>Crosshair</option>
						</select>
					</div>`;
			case "keybind":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div class="hp-row">
							<span>Quick Bind</span>
							<button class="hp-key" type="button" data-demo="keybind">[F]</button>
						</div>
					</div>`;
			case "textbox":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div>Custom Label</div>
						<input class="hp-input" type="text" placeholder="Enter text..." />
					</div>`;
			case "colorpicker":
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div class="hp-row">
							<span>Theme Accent</span>
							<input class="hp-swatch" type="color" value="#dc2a2a" data-demo="color" />
						</div>
					</div>`;
			default:
				return `
					<div class="halcyon-preview-box">
						<div class="halcyon-preview-title">Live Preview</div>
						<div class="hp-sep">Info</div>
						<div style="color:#eaeaea;">Status: Ready</div>
						<div style="color:#888;margin-top:4px;">Press RightShift to toggle.</div>
					</div>`;
		}
	}

	function renderFrameworkSelector() {
		selectEl.innerHTML = frameworks
			.map((fw) => `<option value="${escapeHtml(fw.id)}">${escapeHtml(fw.name)} (${escapeHtml(fw.version)})</option>`)
			.join("");
		selectEl.value = activeFramework.id;

		cardsEl.innerHTML = frameworks
			.map(
				(fw) => `
				<button type="button" class="fw-card ${fw.id === activeFramework.id ? "active" : ""}" data-fw-id="${escapeHtml(fw.id)}">
					<div class="fw-card-head">
						<span>${escapeHtml(fw.name)}</span>
						<span class="fw-badge">${escapeHtml(fw.version)}</span>
					</div>
					<div class="fw-card-sub">${escapeHtml(fw.styleTag)}</div>
				</button>`
			)
			.join("");

		cardsEl.querySelectorAll("[data-fw-id]").forEach((btn) => {
			btn.addEventListener("click", () => selectFramework(btn.dataset.fwId));
		});
	}

	function renderFrameworkDocs(fw) {
		const navItems = [
			{ id: "overview", label: "Overview & Quick Load" },
			{ id: "init", label: "Initialization" },
			{ id: "library-api", label: "Library API" },
			{ id: "window-tab", label: "Window & Tabs" },
			{ id: "elements", label: "UI Elements" },
			...fw.elements.map((el) => ({ id: `el-${el.id}`, label: el.title, sub: true })),
			{ id: "sample", label: `Sample (${fw.sampleFilename})` },
		];

		navEl.innerHTML = navItems
			.map(
				(item) =>
					`<a class="nav-link ${item.sub ? "sub" : ""}" href="#${escapeHtml(item.id)}">${escapeHtml(item.label)}</a>`
			)
			.join("");

		const sampleLoadSnippet = `loadstring(game:HttpGet("${fw.rawSampleUrl}"))()`;

		contentEl.innerHTML = `
			<section id="overview" class="hero searchable" data-search="${escapeHtml(fw.name + " " + fw.tagline)}">
				<div>
					<h1>${escapeHtml(fw.name)}</h1>
					<div class="hero-meta">
						<span class="pill accent">${escapeHtml(fw.version)}</span>
						<span class="pill">${escapeHtml(fw.styleTag)}</span>
					</div>
					<p class="hero-desc">${escapeHtml(fw.tagline)}</p>
					<div class="hero-actions">
						<button type="button" class="btn btn-accent" id="heroDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
						<button type="button" class="btn" id="heroCopyLoader">Copy Loader</button>
						<button type="button" class="btn" id="heroCopySample">Copy Sample Runner</button>
						<a class="btn" href="${escapeHtml(fw.rawSampleUrl)}" target="_blank" rel="noopener">Raw Sample</a>
					</div>
					${codeBlock("Load Framework (GitHub Raw)", fw.initCode, "code-hero-loader")}
				</div>
				<div class="hero-preview">
					<img src="${escapeHtml(fw.previewImage)}" alt="${escapeHtml(fw.name)} preview" />
				</div>
			</section>

			<section id="init" class="section-block searchable" data-search="init initialization local loadfile baseurl options">
				<div class="section-header">
					<h2>Initialization</h2>
				</div>
				<div class="card">
					<h3>Online (GitHub HttpGet) &amp; Local (loadfile)</h3>
					<p>By default, calling <code>Init()</code> uses local <code>loadfile</code> if present and automatically falls back to GitHub raw <code>HttpGet</code>.</p>
					${codeBlock("Run Sample via HttpGet", sampleLoadSnippet, "code-sample-runner")}
					${codeBlock("Local Development (Potassium Workspace)", fw.localInitCode, "code-local-init")}
					${renderTable(fw.initOptions, [
						{ key: "name", label: "Option", code: true },
						{ key: "type", label: "Type", code: true },
						{ key: "def", label: "Default", code: true },
						{ key: "desc", label: "Description" },
					])}
				</div>
			</section>

			<section id="library-api" class="section-block searchable" data-search="library api notify watermark keybind list accent config save load unload">
				<div class="section-header">
					<h2>Library API</h2>
				</div>
				<div class="card">
					${renderTable(fw.libraryMethods, [
						{ key: "name", label: "Method", code: true },
						{ key: "desc", label: "Description" },
					])}
				</div>
			</section>

			<section id="window-tab" class="section-block searchable" data-search="window tab section addtab addleftsection addrightsection">
				<div class="section-header">
					<h2>Window, Tabs &amp; Sections</h2>
				</div>
				<div class="card">
					${codeBlock("Creating Window, Tabs & Sections", fw.windowApi, "code-window-api")}
					${renderTable(fw.windowMethods, [
						{ key: "name", label: "Method", code: true },
						{ key: "desc", label: "Description" },
					])}
				</div>
			</section>

			<section id="elements" class="section-block">
				<div class="section-header">
					<h2>UI Elements Reference</h2>
				</div>
				${fw.elements
					.map(
						(el) => `
						<div id="el-${escapeHtml(el.id)}" class="card searchable" data-search="${escapeHtml(el.title + " " + el.method + " " + el.summary)}">
							<h3>${escapeHtml(el.title)} — <code>${escapeHtml(el.method)}</code></h3>
							<p>${escapeHtml(el.summary)}</p>
							<div class="element-grid">
								<div>
									${codeBlock(el.method, el.code, `code-el-${el.id}`)}
									${renderTable(el.options, [
										{ key: "name", label: "Option", code: true },
										{ key: "type", label: "Type", code: true },
										{ key: "def", label: "Default", code: true },
										{ key: "desc", label: "Description" },
									])}
								</div>
								<div>${demoMarkup(el)}</div>
							</div>
						</div>`
					)
					.join("")}
			</section>

			<section id="sample" class="section-block searchable" data-search="sample template full script download ${escapeHtml(fw.sampleFilename)}">
				<div class="section-header">
					<h2>Full Sample Template (${escapeHtml(fw.sampleFilename)})</h2>
					<button type="button" class="btn btn-accent" id="sampleDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
				</div>
				<div class="card">
					${codeBlock(`Samples/${fw.sampleFilename}`, fw.sampleCode, "code-full-sample")}
				</div>
			</section>
		`;

		bindContentHandlers(fw, sampleLoadSnippet);
		applySearchFilter();
	}

	function bindContentHandlers(fw, sampleLoadSnippet) {
		document.getElementById("heroDownloadBtn").addEventListener("click", () => downloadSample(fw));
		document.getElementById("sampleDownloadBtn").addEventListener("click", () => downloadSample(fw));
		document.getElementById("heroCopyLoader").addEventListener("click", () => copyText(fw.initCode, "loader snippet"));
		document.getElementById("heroCopySample").addEventListener("click", () => copyText(sampleLoadSnippet, "sample runner"));

		contentEl.querySelectorAll("[data-copy-id]").forEach((btn) => {
			btn.addEventListener("click", () => {
				const codeNode = document.getElementById(btn.dataset.copyId);
				if (codeNode) copyText(codeNode.textContent, "code");
			});
		});

		// Interactive live previews
		contentEl.querySelectorAll('[data-demo="toggle"]').forEach((el) => {
			el.addEventListener("click", () => el.classList.toggle("on"));
		});
		contentEl.querySelectorAll('[data-demo="btn-a"]').forEach((el) => {
			el.addEventListener("click", () => showToast("Action executed!"));
		});
		contentEl.querySelectorAll('[data-demo="btn-b"]').forEach((el) => {
			el.addEventListener("click", () => showToast("Values reset"));
		});
		contentEl.querySelectorAll('[data-demo="slider"]').forEach((slider) => {
			const lbl = slider.parentElement.querySelector('[data-demo="slider-lbl"]');
			slider.addEventListener("input", () => {
				lbl.textContent = `Speed Multiplier: ${Number(slider.value).toFixed(1)}x`;
			});
		});
		contentEl.querySelectorAll('[data-demo="keybind"]').forEach((btn) => {
			btn.addEventListener("click", () => {
				btn.textContent = "[...]";
				const onKey = (e) => {
					e.preventDefault();
					btn.textContent = e.key === "Escape" || e.key === "Backspace" ? "[None]" : `[${e.key.toUpperCase()}]`;
					window.removeEventListener("keydown", onKey);
				};
				window.addEventListener("keydown", onKey, { once: true });
			});
		});
		contentEl.querySelectorAll('[data-demo="color"]').forEach((picker) => {
			picker.addEventListener("input", () => {
				document.documentElement.style.setProperty("--accent", picker.value);
			});
		});
	}

	function applySearchFilter() {
		const q = searchEl.value.trim().toLowerCase();
		const items = contentEl.querySelectorAll(".searchable");
		items.forEach((node) => {
			if (!q) {
				node.classList.remove("hidden-by-search");
				return;
			}
			const haystack = (node.dataset.search || "") + " " + node.textContent;
			node.classList.toggle("hidden-by-search", !haystack.toLowerCase().includes(q));
		});
	}

	function selectFramework(id) {
		const found = frameworks.find((f) => f.id === id);
		if (!found) return;
		activeFramework = found;
		renderFrameworkSelector();
		renderFrameworkDocs(activeFramework);
	}

	selectEl.addEventListener("change", (e) => selectFramework(e.target.value));
	topDownloadBtn.addEventListener("click", () => downloadSample(activeFramework));
	searchEl.addEventListener("input", applySearchFilter);

	window.addEventListener("keydown", (e) => {
		if (e.key === "/" && document.activeElement !== searchEl && document.activeElement.tagName !== "INPUT") {
			e.preventDefault();
			searchEl.focus();
		}
	});

	if (frameworks.length > 0) {
		renderFrameworkSelector();
		renderFrameworkDocs(activeFramework);
	}
})();

