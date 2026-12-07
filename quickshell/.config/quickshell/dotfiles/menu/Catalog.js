.pragma library

// A hierarquia e os atalhos seguem o menu do Omarchy 4.6.0 (MIT).
// https://github.com/omacom/omarchy/blob/v4.6.0/default/omarchy/omarchy-menu.jsonc
const entries = [
    {id: "apps", label: "Aplicativos", icon: "󰀻", keywords: "apps launcher programas"},
    {id: "appearance", label: "Aparência", icon: "󰏘", keywords: "appearance style"},
    {id: "actions", label: "Ações", icon: "󱓞", keywords: "trigger ações rápidas"},
    {id: "settings", label: "Configurações", icon: "", keywords: "setup settings controles"},
    {id: "learn", label: "Ajuda", icon: "󰧑", keywords: "learn manual"},
    {id: "system", label: "Sistema", icon: "󰐥", keywords: "system power energia"},

    {id: "appearance.themes", label: "Temas", icon: "󰸌", keywords: "theme trocar paleta cores", need: "themes"},
    {id: "appearance.wallpaper", label: "Papel de parede", icon: "󰸉", keywords: "background wallpaper imagem", need: "wallpaper", tool: "theme", args: ["wallpaper", "--pick"]},
    {id: "appearance.wallpaper-reset", label: "Restaurar o fundo do tema", icon: "󰑐", need: "themes", tool: "theme", args: ["wallpaper", "--clear"]},
    {id: "appearance.bar", label: "Mostrar ou ocultar a barra", icon: "󰍜", keywords: "bar toggle", toggle: "bar"},

    {id: "actions.capture", label: "Captura", icon: "󰄀", keywords: "screenshot screenrecord printscreen gravação"},
    {id: "actions.capture.smart", label: "Capturar área, janela ou tela", icon: "󰄀", keywords: "screenshot congelar printscreen", tool: "desktop", args: ["screenshot", "smart"]},
    {id: "actions.capture.region", label: "Capturar região", icon: "󰆞", keywords: "screenshot printscreen área", tool: "desktop", args: ["screenshot", "region"]},
    {id: "actions.capture.windows", label: "Escolher uma janela", icon: "󰍹", keywords: "window screenshot", tool: "desktop", args: ["screenshot", "windows"]},
    {id: "actions.capture.monitor", label: "Capturar monitor em foco", icon: "󰍹", keywords: "display screen", tool: "desktop", args: ["screenshot", "monitor"]},
    {id: "actions.capture.full", label: "Capturar todos os monitores", icon: "󰍹", keywords: "fullscreen screenshot tela inteira", tool: "desktop", args: ["screenshot", "fullscreen"]},
    {id: "actions.capture.scroll", label: "Iniciar ou finalizar captura com rolagem", icon: "󰍎", keywords: "scroll captura longa", tool: "desktop", args: ["screenshot", "scroll"]},
    {id: "actions.capture.edit", label: "Capturar e anotar", icon: "󰏫", keywords: "editar satty redigir", need: "screenshot-edit", tool: "desktop", args: ["screenshot", "smart", "edit"]},
    {id: "actions.capture.text", label: "Copiar texto da tela", icon: "󰦨", keywords: "ocr extrair", need: "screenshot-text", tool: "desktop", args: ["screenshot", "text"]},
    {id: "actions.capture.qr", label: "Ler um QR code", icon: "󰐲", keywords: "qr copiar", need: "screenshot-qr", tool: "desktop", args: ["screenshot", "qr"]},
    {id: "actions.capture.record", label: "Iniciar ou parar gravação", icon: "󰕧", keywords: "screenrecord gravar vídeo", tool: "desktop", args: ["record"]},
    {id: "actions.capture.color", label: "Copiar cor da tela", icon: "󰈊", keywords: "color picker", command: ["hyprpicker", "-a"]},
    {id: "actions.clipboard", label: "Histórico da área de transferência", icon: "󰅇", keywords: "clipboard copiar colar", tool: "desktop", args: ["clipboard"]},
    {id: "actions.emoji", label: "Emojis", icon: "󰞅", need: "emoji", tool: "desktop", args: ["emoji"]},
    {id: "actions.dnd", label: "Alternar Não Perturbe", icon: "󰂛", keywords: "dnd silenciar notificações", need: "notifications", toggle: "dnd"},
    {id: "actions.nightlight", label: "Alternar luz noturna", icon: "󰖔", keywords: "night light filtro azul", toggle: "nightLight"},
    {id: "actions.stay-awake", label: "Alternar Manter acordado", icon: "󰅶", keywords: "stay awake impedir bloqueio inatividade", toggle: "stayAwake"},
    {id: "actions.presentation", label: "Alternar modo apresentação", icon: "󰐨", keywords: "presentation foco tela compartilhamento", toggle: "presentation"},
    {id: "actions.reminders", label: "Lembretes", icon: "󰢌", keywords: "reminders", need: "reminders", panel: "reminders"},

    {id: "settings.controls", label: "Controles", icon: "󰒓", keywords: "painéis widgets"},
    {id: "settings.controls.monitors", label: "Monitores", icon: "󰍹", keywords: "display telas posição layout brilho", panel: "monitors"},
    {id: "settings.controls.network", label: "Rede", icon: "󰖩", keywords: "network conexão wifi internet", panel: "network"},
    {id: "settings.controls.bluetooth", label: "Bluetooth", icon: "󰂯", keywords: "parear", panel: "bluetooth"},
    {id: "settings.controls.audio", label: "Áudio", icon: "󰕾", keywords: "audio sound volume entrada saída microfone", panel: "audio"},
    {id: "settings.controls.media", label: "Mídia", icon: "󰐊", keywords: "media player música", panel: "media"},
    {id: "settings.controls.keyboard", label: "Teclado", icon: "󰌌", keywords: "keyboard layout", panel: "keyboard"},
    {id: "settings.controls.notifications", label: "Histórico de notificações", icon: "󰂚", keywords: "notifications avisos", need: "notifications", panel: "notifications"},
    {id: "settings.controls.agents", label: "Agentes", icon: "󰚩", keywords: "agent consumo codex", panel: "agents"},
    {id: "settings.controls.calendar", label: "Calendário", icon: "󰃭", keywords: "calendar relógio", panel: "calendar"},
    {id: "settings.controls.world-clock", label: "Relógio mundial", icon: "󰥔", keywords: "timezone fuso horário", panel: "worldClock"},
    {id: "settings.controls.weather", label: "Previsão do tempo", icon: "󰖐", keywords: "weather clima", need: "weather", panel: "weather"},

    {id: "settings.defaults", label: "Aplicativos padrão", icon: "󰓎", keywords: "defaults mime associações", need: "defaults"},
    {id: "settings.defaults.browser", label: "Navegador", icon: "󰖟", role: "browser", categories: ["WebBrowser"]},
    {id: "settings.defaults.terminal", label: "Terminal", icon: "󰆍", role: "terminal", categories: ["TerminalEmulator"]},
    {id: "settings.defaults.files", label: "Arquivos", icon: "󰉋", role: "files", categories: ["FileManager"]},
    {id: "settings.defaults.pdf", label: "PDF", icon: "󰈦", role: "pdf", categories: ["Office", "Viewer"], mimeTypes: ["application/pdf"]},
    {id: "settings.defaults.image", label: "Imagens", icon: "󰋩", role: "image", categories: ["ImageViewer"], mimeTypes: ["image/png", "image/jpeg"]},
    {id: "settings.defaults.video", label: "Vídeo", icon: "󰕧", role: "video", categories: ["Video", "Player"], mimeTypes: ["video/mp4"]},
    {id: "settings.defaults.audio", label: "Áudio", icon: "󰎈", role: "audio", categories: ["Audio", "Player"], mimeTypes: ["audio/mpeg"]},
    {id: "settings.defaults.text", label: "Editor de texto", icon: "󰈙", role: "text", categories: ["TextEditor"], mimeTypes: ["text/plain"]},

    {id: "settings.files", label: "Arquivos de configuração", icon: "󰉋", keywords: "config dotfiles editar hyprland quickshell", tool: "desktop", args: ["config"]},

    {id: "learn.bindings", label: "Atalhos do teclado", icon: "󰌌", keywords: "keybindings teclas ajuda", tool: "desktop", args: ["bindings"]},
    {id: "learn.hyprland", label: "Manual do Hyprland", icon: "󰖟", keywords: "hyprland wiki docs", command: ["xdg-open", "https://wiki.hypr.land/"]},
    {id: "learn.quickshell", label: "Manual do Quickshell", icon: "󰖟", keywords: "quickshell wiki docs", command: ["xdg-open", "https://quickshell.org/docs/"]},

    {id: "system.lock", label: "Bloquear sessão", icon: "󰌾", keywords: "lock", tool: "desktop", args: ["lock"]},
    {id: "system.suspend", label: "Suspender", icon: "󰒲", keywords: "sleep suspend", command: ["systemctl", "suspend"]},
    {id: "system.logout", label: "Encerrar sessão", icon: "󰍃", keywords: "logout sair", command: ["uwsm", "stop"], confirm: true},
    {id: "system.reboot", label: "Reiniciar", icon: "󰜉", keywords: "reboot restart", command: ["systemctl", "reboot"], confirm: true},
    {id: "system.shutdown", label: "Desligar", icon: "󰐥", keywords: "shutdown poweroff", command: ["systemctl", "poweroff"], confirm: true}
];

function normalize(value) {
    return String(value || "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
}

function parentId(id) {
    return id.includes(".") ? id.slice(0, id.lastIndexOf(".")) : "root";
}

function acceptsApp(entry, role) {
    const categories = entry.categories || [];
    const types = entry.mimeTypes || [];
    if (role.mimeTypes && types.length)
        return role.mimeTypes.some(type => types.includes(type));
    return role.categories.every(category => categories.includes(category));
}

function filter(rows, query) {
    const words = normalize(query).trim().split(/\s+/).filter(Boolean);
    if (words.length === 0)
        return rows;
    return rows.map(row => {
        const label = normalize(row.label);
        const haystack = [label, normalize(row.detail), normalize(row.keywords)].join(" ");
        if (!words.every(word => haystack.includes(word)))
            return null;
        return {row, score: words.reduce((score, word) => score +
            (label.startsWith(word) ? 3 : label.includes(word) ? 2 : 1), 0)};
    }).filter(Boolean).sort((a, b) => b.score - a.score).map(match => match.row);
}

function catalog(available, appEntries, themes, custom) {
    const records = new Map();
    for (const entry of entries)
        records.set(entry.id, entry);
    for (const entry of custom) {
        if (!entry || typeof entry.id !== "string" ||
                !/^[a-z0-9-]+(\.[a-z0-9-]+)*$/.test(entry.id) || entry.id === "root")
            continue;
        if (entry.hidden === true) {
            records.delete(entry.id);
        } else if (typeof entry.label === "string" && entry.label &&
                (!entry.command || (Array.isArray(entry.command) && entry.command.length > 0 &&
                    entry.command.every(arg => typeof arg === "string")))) {
            const {id, label, icon, command, keywords, confirm} = entry;
            const original = records.get(id) || {};
            records.set(id, Object.assign({}, original, {
                id, label, icon: icon ?? original.icon, keywords: keywords ?? original.keywords
            },
                command ? {command, panel: undefined, toggle: undefined, tool: undefined, confirm} : {}));
        }
    }

    const orderedApps = appEntries.filter(app => app.id && app.name)
        .sort((a, b) => a.name.localeCompare(b.name));
    for (const app of orderedApps) {
        const id = "apps." + appRowId(app.id);
        records.set(id, {
            id, label: app.name, detail: app.genericName || "",
            appIcon: app.icon, keywords: [app.id, app.comment, ...(app.keywords || [])].join(" "),
            appId: app.id
        });
    }
    for (const theme of themes) {
        if (!theme || typeof theme.id !== "string" || !/^[a-z0-9-]+$/.test(theme.id) ||
                typeof theme.name !== "string")
            continue;
        const id = "appearance.themes." + theme.id;
        records.set(id, {
            id, label: theme.name, detail: theme.active ? "Ativo" : "",
            icon: theme.active ? "󰄬" : "󰸌", tool: "theme", args: ["set", theme.id]
        });
    }
    for (const role of entries.filter(entry => entry.role)) {
        for (const app of orderedApps.filter(app => acceptsApp(app, role))) {
            const id = role.id + "." + appRowId(app.id);
            records.set(id, {id, label: app.name, appIcon: app.icon, tool: "apps",
                args: ["default", role.role, desktopId(app.id)]});
        }
    }

    const visible = new Map();
    for (const [id, entry] of records) {
        let current = entry;
        while (current && (!current.need || available.includes(current.need))) {
            const parent = parentId(current.id);
            if (parent === "root") {
                visible.set(id, entry);
                break;
            }
            current = records.get(parent);
        }
    }
    const groups = new Set(Array.from(visible.keys(), id => parentId(id)));
    return Array.from(visible.values(), entry => {
        const parent = parentId(entry.id);
        return Object.assign({}, entry, {
            parent,
            group: groups.has(entry.id) || entry.id === "apps" || entry.id === "appearance.themes" || !!entry.role,
            detail: entry.detail || visible.get(parent)?.label || ""
        });
    }).filter(row => row.group || row.command || row.panel || row.tool || row.toggle || row.appId);
}

function desktopId(id) {
    return id.endsWith(".desktop") ? id : id + ".desktop";
}

function appRowId(id) {
    return encodeURIComponent(id).replace(/\./g, "%2E");
}
