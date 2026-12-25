(function () {
	const categories = window.VALKYRIE_CATEGORIES || [];
	const frameworks = window.VALKYRIE_FRAMEWORKS || [];

	const fwCategoryBar = document.getElementById("fwCategoryBar");
	const frameworkGrid = document.getElementById("frameworkGrid");
	const contentEl = document.getElementById("frameworkContent");
	const searchEl = document.getElementById("searchInput");
	const toastEl = document.getElementById("toast");
	const topDownloadBtn = document.getElementById("downloadSampleTop");

	const DOC_TABS = [
		{ id: "all", label: "All Docs" },
		{ id: "init", label: "Initialization" },
		{ id: "library", label: "Library & Overlays" },
		{ id: "window", label: "Window & Sections" },
		{ id: "elements", label: "UI Elements" },
		{ id: "sample", label: "Sample Template" },
	];

	let activeFwCategory = "all";
	let activeFramework = frameworks[0];
	let activeDocTab = "all";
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

	function renderFrameworkHub() {
		fwCategoryBar.innerHTML = categories
			.map((cat) => {
				const count =
					cat.id === "all"
						? frameworks.length
						: frameworks.filter((f) => f.category === cat.id).length;
				return `
					<button type="button" class="cat-tab ${cat.id === activeFwCategory ? "active" : ""}" data-cat-id="${escapeHtml(cat.id)}">
						<span>${escapeHtml(cat.label)}</span>
						<span class="cat-count">${count}</span>
					</button>`;
			})
			.join("");

		fwCategoryBar.querySelectorAll("[data-cat-id]").forEach((btn) => {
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
				<div class="empty-category">
					No frameworks in this category yet — more Valkyrie UI styles coming soon.
				</div>`;
			return;
		}

		frameworkGrid.innerHTML = list
			.map(
				(fw) => `
				<button type="button" class="fw-card ${activeFramework && fw.id === activeFramework.id ? "active" : ""}" data-fw-id="${escapeHtml(fw.id)}">
					<div class="fw-card-top">
						<span class="fw-card-title">${escapeHtml(fw.name)}</span>
						<span class="fw-badge">${escapeHtml(fw.version)}</span>
					</div>
					<div class="fw-card-cat">${escapeHtml(fw.categoryLabel)} • ${escapeHtml(fw.styleTag)}</div>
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

	function getFilteredFrameworks() {
		if (activeFwCategory === "all") return frameworks;
		return frameworks.filter((f) => f.category === activeFwCategory);
	}

	function renderFrameworkDocs(fw) {
		if (!fw) {
			contentEl.innerHTML = "";
			return;
		}

		const sampleLoadSnippet = `loadstring(game:HttpGet("${fw.rawSampleUrl}"))()`;

		contentEl.innerHTML = `
			<section class="hero searchable" data-search="${escapeHtml(fw.name + " " + fw.tagline)}">
				<div>
					<h2>${escapeHtml(fw.name)}</h2>
					<div class="hero-meta">
						<span class="pill accent">${escapeHtml(fw.version)}</span>
						<span class="pill">${escapeHtml(fw.categoryLabel)}</span>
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

			<div id="docCategoryTabs" class="doc-tabs" role="tablist" aria-label="Documentation Categories">
				${DOC_TABS.map(
					(t) =>
						`<button type="button" class="cat-tab ${t.id === activeDocTab ? "active" : ""}" data-doc-tab="${escapeHtml(t.id)}">${escapeHtml(t.label)}</button>`
				).join("")}
			</div>

			<section data-doc-group="init" class="section-block searchable" data-search="init initialization local loadfile baseurl options">
				<div class="section-header">
					<h3>Initialization</h3>
				</div>
				<div class="card">
					<h4>Online (GitHub HttpGet) &amp; Local (loadfile)</h4>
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

			<section data-doc-group="library" class="section-block searchable" data-search="library api notify watermark keybind list accent config save load unload">
				<div class="section-header">
					<h3>Library &amp; Overlays API</h3>
				</div>
				<div class="card">
					${renderTable(fw.libraryMethods, [
						{ key: "name", label: "Method", code: true },
						{ key: "desc", label: "Description" },
					])}
				</div>
			</section>

			<section data-doc-group="window" class="section-block searchable" data-search="window tab section addtab addleftsection addrightsection">
				<div class="section-header">
					<h3>Window, Tabs &amp; Sections</h3>
				</div>
				<div class="card">
					${codeBlock("Creating Window, Tabs & Sections", fw.windowApi, "code-window-api")}
					${renderTable(fw.windowMethods, [
						{ key: "name", label: "Method", code: true },
						{ key: "desc", label: "Description" },
					])}
				</div>
			</section>

			<section data-doc-group="elements" class="section-block">
				<div class="section-header">
					<h3>UI Elements Reference</h3>
				</div>
				${fw.elements
					.map(
						(el) => `
						<div id="el-${escapeHtml(el.id)}" class="card searchable" data-search="${escapeHtml(el.group + " " + el.title + " " + el.method + " " + el.summary)}">
							<h4>${escapeHtml(el.title)} — <code>${escapeHtml(el.method)}</code> <span class="pill">${escapeHtml(el.group)}</span></h4>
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

			<section data-doc-group="sample" class="section-block searchable" data-search="sample template full script download ${escapeHtml(fw.sampleFilename)}">
				<div class="section-header">
					<h3>Full Sample Template (${escapeHtml(fw.sampleFilename)})</h3>
					<button type="button" class="btn btn-accent" id="sampleDownloadBtn">Download ${escapeHtml(fw.sampleFilename)}</button>
				</div>
				<div class="card">
					${codeBlock(`Samples/${fw.sampleFilename}`, fw.sampleCode, "code-full-sample")}
				</div>
			</section>
		`;

		bindContentHandlers(fw, sampleLoadSnippet);
		applyFilters();
	}

	function bindContentHandlers(fw, sampleLoadSnippet) {
		document.getElementById("heroDownloadBtn").addEventListener("click", () => downloadSample(fw));
		document.getElementById("sampleDownloadBtn").addEventListener("click", () => downloadSample(fw));
		document.getElementById("heroCopyLoader").addEventListener("click", () => copyText(fw.initCode, "loader snippet"));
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

	function applyFilters() {
		const q = searchEl.value.trim().toLowerCase();

		contentEl.querySelectorAll("[data-doc-group]").forEach((sec) => {
			const groupMatch = activeDocTab === "all" || sec.dataset.docGroup === activeDocTab;
			sec.classList.toggle("hidden-item", !groupMatch);
		});

		contentEl.querySelectorAll(".searchable").forEach((node) => {
			if (!q) {
				if (!node.hasAttribute("data-doc-group")) {
					node.classList.remove("hidden-item");
				}
				return;
			}
			const haystack = (node.dataset.search || "") + " " + node.textContent;
			const match = haystack.toLowerCase().includes(q);
			if (node.hasAttribute("data-doc-group")) {
				const groupMatch = activeDocTab === "all" || node.dataset.docGroup === activeDocTab;
				node.classList.toggle("hidden-item", !(groupMatch && match));
			} else {
				node.classList.toggle("hidden-item", !match);
			}
		});
	}

	topDownloadBtn.addEventListener("click", () => downloadSample(activeFramework));
	searchEl.addEventListener("input", applyFilters);

	window.addEventListener("keydown", (e) => {
		if (e.key === "/" && document.activeElement !== searchEl && document.activeElement.tagName !== "INPUT") {
			e.preventDefault();
			searchEl.focus();
		}
	});

	renderFrameworkHub();
	renderFrameworkDocs(activeFramework);
})();
