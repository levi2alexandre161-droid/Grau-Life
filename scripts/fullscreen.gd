extends RefCounted

# Use a DOM click so the browser still has the user's activation on touch devices.
static func install():
	if not OS.has_feature("web"): return
	JavaScriptBridge.eval("""
	(() => {
		if (document.getElementById('gl-screen')) return;
		const button = document.createElement('button');
		button.id = 'gl-screen';
		button.style.cssText = 'position:fixed;z-index:99;top:17%;right:max(12px,env(safe-area-inset-right));display:flex;align-items:center;gap:6px;min-height:38px;padding:8px 12px;border:1px solid #ffffff77;border-radius:14px;background:#101929de;color:white;font:bold clamp(12px,1.8vh,18px) system-ui;touch-action:manipulation;cursor:pointer';
		const root = document.documentElement;
		const active = () => document.fullscreenElement || document.webkitFullscreenElement;
		const refresh = () => {
			button.textContent = active() ? '↙  Sair da tela cheia' : '⛶  Tela cheia';
			button.setAttribute('aria-pressed', String(!!active()));
			window.dispatchEvent(new Event('resize'));
		};
		const toggle = async () => {
			try {
				if (active()) {
					await (document.exitFullscreen || document.webkitExitFullscreen).call(document);
				} else {
					await (root.requestFullscreen || root.webkitRequestFullscreen).call(root);
				}
			} catch {
				button.textContent = 'Tela cheia indisponível';
				setTimeout(refresh, 2500);
			}
			document.querySelector('canvas')?.focus();
		};
		button.onclick = toggle;
		document.addEventListener('fullscreenchange', refresh);
		document.addEventListener('webkitfullscreenchange', refresh);
		document.body.appendChild(button);
		refresh();
	})();
	""",true)
