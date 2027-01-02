/// Options: key bindings, volumes, display and developer settings, saved in settings.ini.
/// Each key set (player 1, who is also the one player alone and online, and player 2) plays with the keyboard or with a controller
/// (settings.devices), and has its own keys (settings.keys) and controller buttons (settings.pads).

#macro KEY_SLOTS 4              // keys each action can have
#macro SETTINGS_FILE "settings.ini"

/// The actions a snake can be given keys for, in the order the Controls page lists them.
function key_actions()
{
    return [
        { name: "left",   label: "Move left" },
        { name: "right",  label: "Move right" },
        { name: "down",   label: "Down / drop through" },
        { name: "jump",   label: "Jump" },
        { name: "tongue", label: "Tongue" },
        { name: "roll",   label: "Roll (hold)" },
        { name: "boost",  label: "Boost" },
        { name: "parry",  label: "Parry" },
    ];
}

/// The two key sets, as the Controls page shows them. Player 1's keys are also the ones for
/// playing alone and online.
function key_sets()
{
    return [
        { name: "p1",   label: "PLAYER 1" },
        { name: "p2",   label: "PLAYER 2" },
    ];
}

/// The default keys of set _set: "p1" (also alone and online) or "p2" (the number pad, so two
/// can share one keyboard). Every action gets KEY_SLOTS slots; -1 is an empty slot.
function key_defaults(_set)
{
    var _k;
    switch (_set)
    {
        case "p1":
            _k = { left: [vk_left, ord("A")], right: [vk_right, ord("D")], down: [vk_down, ord("S")],
                   jump: [ord("Z"), vk_space, vk_up, ord("W")], tongue: [ord("X"), ord("J")], roll: [vk_shift], boost: [ord("C")],
                   parry: [vk_lcontrol] };
            break;
        default:
            _k = { left: [vk_numpad4], right: [vk_numpad6], down: [vk_numpad5], jump: [vk_numpad8], tongue: [vk_numpad1],
                   roll: [vk_numpad2], boost: [vk_numpad3], parry: [vk_numpad0] };
            break;
    }
    var _acts = key_actions();
    for (var _i = 0; _i < array_length(_acts); _i++)
    {
        var _list = _k[$ _acts[_i].name];
        while (array_length(_list) < KEY_SLOTS) array_push(_list, -1);
    }
    return _k;
}

/// The default controller buttons of a key set (the same for all three): every action gets
/// KEY_SLOTS slots; -1 is an empty slot. (The left stick always moves too.)
function pad_defaults()
{
    var _b = { left: [gp_padl], right: [gp_padr], down: [gp_padd], jump: [gp_face1], tongue: [gp_face3],
               roll: [gp_shoulderr, gp_shoulderl, gp_face4], boost: [gp_face2], parry: [gp_shoulderrb, gp_shoulderlb] };
    var _acts = key_actions();
    for (var _i = 0; _i < array_length(_acts); _i++)
    {
        var _list = _b[$ _acts[_i].name];
        while (array_length(_list) < KEY_SLOTS) array_push(_list, -1);
    }
    return _b;
}

/// The controller buttons a player can be given, in the order pad_capture looks at them.
/// (Start is kept for pausing.)
function pad_buttons()
{
    return [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb,
            gp_select, gp_stickl, gp_stickr, gp_padu, gp_padd, gp_padl, gp_padr];
}

/// A short name for controller button _b.
function pad_name(_b)
{
    if (_b < 0) return "-";
    switch (_b)
    {
        case gp_face1: return "A";
        case gp_face2: return "B";
        case gp_face3: return "X";
        case gp_face4: return "Y";
        case gp_shoulderl: return "LB";
        case gp_shoulderr: return "RB";
        case gp_shoulderlb: return "LT";
        case gp_shoulderrb: return "RT";
        case gp_select: return "Back";
        case gp_start: return "Start";
        case gp_stickl: return "L-Stick";
        case gp_stickr: return "R-Stick";
        case gp_padu: return "D-Up";
        case gp_padd: return "D-Down";
        case gp_padl: return "D-Left";
        case gp_padr: return "D-Right";
    }
    return "Button " + string(_b);
}

/// The controller button pressed this step on any controller (for the Controls page), or -1.
function pad_capture()
{
    var _pads = gamepads_connected();
    var _bs = pad_buttons();
    for (var _p = 0; _p < array_length(_pads); _p++)
    {
        for (var _i = 0; _i < array_length(_bs); _i++) if (gamepad_button_check_pressed(_pads[_p], _bs[_i])) return _bs[_i];
    }
    return -1;
}

/// True while any button in _list is held on any of the controllers _pads.
function pad_held(_pads, _list)
{
    for (var _p = 0; _p < array_length(_pads); _p++)
    {
        for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i] >= 0 && gamepad_button_check(_pads[_p], _list[_i])) return true;
    }
    return false;
}

/// True if any button in _list was pressed this step on any of the controllers _pads.
function pad_pressed(_pads, _list)
{
    for (var _p = 0; _p < array_length(_pads); _p++)
    {
        for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i] >= 0 && gamepad_button_check_pressed(_pads[_p], _list[_i])) return true;
    }
    return false;
}

/// The buttons of _list as "RB / LB", for the hints.
function pads_text(_list)
{
    var _t = "";
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        if (_list[_i] < 0) continue;
        _t += ((_t != "") ? " / " : "") + pad_name(_list[_i]);
    }
    return (_t == "") ? "-" : _t;
}

/// True if button _b (in set _set, action _act) is also used by another action of that set.
/// (Each player has a controller of their own, so the sets can't clash with each other.)
function pad_clashes(_pads, _set, _act, _b)
{
    if (_b < 0) return false;
    var _acts = key_actions();
    var _mine = _pads[$ _set];
    for (var _i = 0; _i < array_length(_acts); _i++)
    {
        if (_acts[_i].name != _act && array_contains(_mine[$ _acts[_i].name], _b)) return true;
    }
    return false;
}

/// True if key set _set plays with a controller (otherwise the keyboard).
function set_uses_pad(_set) { return obj_game.settings.devices[$ _set] == "pad"; }

/// What to press for action _act in key set _set, as the menus and hints show it: its keys, or
/// its controller buttons if that set plays with a controller.
function act_text(_set, _act)
{
    if (touch_on() && _set == "p1") return touch_act_text(_act);
    var _s = obj_game.settings;
    return set_uses_pad(_set) ? pads_text(_s.pads[$ _set][$ _act]) : keys_text(_s.keys[$ _set][$ _act]);
}

/// Every option at its default.
function settings_defaults()
{
    return
    {
        music: 8,           // music volume, 0-10
        sfx: 10,            // sound effects volume, 0-10
        fullscreen: false,
        keys: { p1: key_defaults("p1"), p2: key_defaults("p2") },
        devices: { p1: "keyboard", p2: "keyboard" },     // "keyboard" or "pad"
        pads: { p1: pad_defaults(), p2: pad_defaults() },
        // The touch controls (phones and tablets: see scr_touch).
        touch_size: 100,    // how big the buttons are, in % (70-130)
        touch_see: 50,      // how well they're seen, in % (20-100)
        touch_left: false,  // left-handed: the stick at the right, the buttons at the left
        touch_move: touch_move_defaults(),      // how far each button was moved
        // Developer options (offline games only).
        dev_level: 0,       // the level a new game starts at
        dev_lives: 3,       // lives each snake starts with
        no_damage: false,   // creatures and hazards take no hearts (pits still cost a life)
        show_fps: false,
        show_boxes: false,  // draws the collision boxes over the game (see obj_game's Draw End)
        notes_key: true,    // F3 writes a developer note (see scr_notes)
    };
}

/// The lives the Developer option steps through.
function dev_lives_choices() { return [1, 3, 5, 9, 99]; }

/// The saved options, or the defaults for anything not saved yet.
function settings_load()
{
    var _s = settings_defaults();
    ini_open(SETTINGS_FILE);
    _s.music = clamp(ini_read_real("sound", "music", _s.music), 0, 10);
    _s.sfx = clamp(ini_read_real("sound", "sfx", _s.sfx), 0, 10);
    _s.fullscreen = ini_read_real("display", "fullscreen", _s.fullscreen) != 0;
    _s.touch_size = clamp(ini_read_real("touch", "size", _s.touch_size), 70, 130);
    _s.touch_see = clamp(ini_read_real("touch", "see", _s.touch_see), 20, 100);
    _s.touch_left = ini_read_real("touch", "left_handed", _s.touch_left) != 0;
    var _moved = variable_struct_get_names(_s.touch_move);
    for (var _i = 0; _i < array_length(_moved); _i++)
        _s.touch_move[$ _moved[_i]] = [ini_read_real("touch", _moved[_i] + "_x", 0), ini_read_real("touch", _moved[_i] + "_y", 0)];
    _s.dev_level = max(0, ini_read_real("dev", "level", _s.dev_level));
    _s.dev_lives = max(1, ini_read_real("dev", "lives", _s.dev_lives));
    _s.no_damage = ini_read_real("dev", "no_damage", _s.no_damage) != 0;
    _s.show_fps = ini_read_real("dev", "show_fps", _s.show_fps) != 0;
    _s.show_boxes = ini_read_real("dev", "show_boxes", _s.show_boxes) != 0;
    _s.notes_key = ini_read_real("dev", "notes_key", _s.notes_key) != 0;
    var _sets = key_sets();
    var _acts = key_actions();
    // There used to be a third key set, "solo" (one player), apart from player 1: an older
    // settings.ini has player 1's settings under it.
    var _merged = ini_read_real("keys", "merged", 0) != 0;
    for (var _j = 0; _j < array_length(_sets); _j++)
    {
        var _set = _s.keys[$ _sets[_j].name];
        var _from = (_sets[_j].name == "p1" && !_merged) ? "solo" : _sets[_j].name;
        for (var _i = 0; _i < array_length(_acts); _i++)
        {
            var _saved = ini_read_string("keys", _from + "_" + _acts[_i].name, "");
            if (_saved == "") continue;
            var _parts = string_split(_saved, ",");
            var _list = [];
            for (var _n = 0; _n < KEY_SLOTS; _n++) array_push(_list, (_n < array_length(_parts)) ? real(_parts[_n]) : -1);
            _set[$ _acts[_i].name] = _list;
        }
        var _dev = ini_read_string("devices", _from, "keyboard");
        _s.devices[$ _sets[_j].name] = (_dev == "pad") ? "pad" : "keyboard";
        var _pset = _s.pads[$ _sets[_j].name];
        for (var _i = 0; _i < array_length(_acts); _i++)
        {
            var _saved = ini_read_string("pad", _from + "_" + _acts[_i].name, "");
            if (_saved == "") continue;
            var _parts = string_split(_saved, ",");
            var _list = [];
            for (var _n = 0; _n < KEY_SLOTS; _n++) array_push(_list, (_n < array_length(_parts)) ? real(_parts[_n]) : -1);
            _pset[$ _acts[_i].name] = _list;
        }
    }
    // (Player 2's old keys shared the arrows with what is now player 1's: if any key clashes,
    // player 2 starts again from its new defaults.)
    if (!_merged)
    {
        var _clash = false;
        for (var _i = 0; _i < array_length(_acts); _i++)
        {
            var _l2 = _s.keys.p2[$ _acts[_i].name];
            for (var _n = 0; _n < array_length(_l2); _n++)
            {
                for (var _a = 0; _a < array_length(_acts); _a++) if (_l2[_n] > 0 && array_contains(_s.keys.p1[$ _acts[_a].name], _l2[_n])) _clash = true;
            }
        }
        if (_clash) _s.keys.p2 = key_defaults("p2");
    }
    ini_close();
    return _s;
}

/// Saves options _s to settings.ini.
function settings_save(_s)
{
    ini_open(SETTINGS_FILE);
    ini_write_real("sound", "music", _s.music);
    ini_write_real("sound", "sfx", _s.sfx);
    ini_write_real("display", "fullscreen", _s.fullscreen);
    ini_write_real("touch", "size", _s.touch_size);
    ini_write_real("touch", "see", _s.touch_see);
    ini_write_real("touch", "left_handed", _s.touch_left);
    var _moved = variable_struct_get_names(_s.touch_move);
    for (var _i = 0; _i < array_length(_moved); _i++)
    {
        ini_write_real("touch", _moved[_i] + "_x", _s.touch_move[$ _moved[_i]][0]);
        ini_write_real("touch", _moved[_i] + "_y", _s.touch_move[$ _moved[_i]][1]);
    }
    ini_write_real("dev", "level", _s.dev_level);
    ini_write_real("dev", "lives", _s.dev_lives);
    ini_write_real("dev", "no_damage", _s.no_damage);
    ini_write_real("dev", "show_fps", _s.show_fps);
    ini_write_real("dev", "show_boxes", _s.show_boxes);
    ini_write_real("dev", "notes_key", _s.notes_key);
    var _sets = key_sets();
    var _acts = key_actions();
    for (var _j = 0; _j < array_length(_sets); _j++)
    {
        var _set = _s.keys[$ _sets[_j].name];
        for (var _i = 0; _i < array_length(_acts); _i++)
        {
            var _list = _set[$ _acts[_i].name];
            var _txt = "";
            for (var _n = 0; _n < array_length(_list); _n++) _txt += ((_n > 0) ? "," : "") + string(_list[_n]);
            ini_write_string("keys", _sets[_j].name + "_" + _acts[_i].name, _txt);
        }
        ini_write_string("devices", _sets[_j].name, _s.devices[$ _sets[_j].name]);
        var _pset = _s.pads[$ _sets[_j].name];
        for (var _i = 0; _i < array_length(_acts); _i++)
        {
            var _list = _pset[$ _acts[_i].name];
            var _txt = "";
            for (var _n = 0; _n < array_length(_list); _n++) _txt += ((_n > 0) ? "," : "") + string(_list[_n]);
            ini_write_string("pad", _sets[_j].name + "_" + _acts[_i].name, _txt);
        }
    }
    // (The old one-player set lives on as player 1: its entries go.)
    ini_write_real("keys", "merged", 1);
    for (var _i = 0; _i < array_length(_acts); _i++)
    {
        ini_key_delete("keys", "solo_" + _acts[_i].name);
        ini_key_delete("pad", "solo_" + _acts[_i].name);
    }
    ini_key_delete("devices", "solo");
    ini_close();
}

/// True while any key in _list is held.
function keys_held(_list)
{
    for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i] > 0 && keyboard_check(_list[_i])) return true;
    return false;
}

/// True if any key in _list was pressed this step.
function keys_pressed(_list)
{
    for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i] > 0 && keyboard_check_pressed(_list[_i])) return true;
    return false;
}

/// The key pressed this step (for "press a key" on the Controls page), or -1.
function key_capture()
{
    // (Left and right Ctrl are told apart: Parry is Left Ctrl for one player and player 1,
    // Right Ctrl for player 2.)
    if (keyboard_check_pressed(vk_lcontrol)) return vk_lcontrol;
    if (keyboard_check_pressed(vk_rcontrol)) return vk_rcontrol;
    for (var _k = 8; _k < 256; _k++)
    {
        // Left / right Shift, Ctrl and Alt also show up as plain Shift, Ctrl and Alt (16-18).
        if (_k >= 160 && _k <= 165) continue;
        if (keyboard_check_pressed(_k)) return _k;
    }
    return -1;
}

/// Keys the game keeps for itself: they can't be given to a snake.
function key_reserved(_k)
{
    return _k == vk_escape || _k == ord("P") || _k == ord("M") || _k == ord("T") || _k == vk_f1 || _k == vk_f2 || _k == vk_f3;
}

/// A short name for key code _k.
function key_name(_k)
{
    if (_k < 0) return "-";
    if ((_k >= ord("A") && _k <= ord("Z")) || (_k >= ord("0") && _k <= ord("9"))) return chr(_k);
    if (_k >= vk_numpad0 && _k <= vk_numpad9) return "Num " + string(_k - vk_numpad0);
    if (_k >= vk_f1 && _k <= vk_f12) return "F" + string(_k - vk_f1 + 1);
    switch (_k)
    {
        case vk_left: return "Left";
        case vk_right: return "Right";
        case vk_up: return "Up";
        case vk_down: return "Down";
        case vk_space: return "Space";
        case vk_shift: return "Shift";
        case vk_control: return "Ctrl";
        case vk_lcontrol: return "Left Ctrl";
        case vk_rcontrol: return "Right Ctrl";
        case vk_alt: return "Alt";
        case vk_enter: return "Enter";
        case vk_backspace: return "Backspace";
        case vk_tab: return "Tab";
        case vk_insert: return "Insert";
        case vk_delete: return "Delete";
        case vk_home: return "Home";
        case vk_end: return "End";
        case vk_pageup: return "Page Up";
        case vk_pagedown: return "Page Down";
        case vk_multiply: return "Num *";
        case vk_add: return "Num +";
        case vk_subtract: return "Num -";
        case vk_divide: return "Num /";
        case vk_decimal: return "Num .";
        case 186: return ";";
        case 187: return "=";
        case 188: return ",";
        case 189: return "-";
        case 190: return ".";
        case 191: return "/";
        case 192: return "`";
        case 219: return "[";
        case 220: return "\\";
        case 221: return "]";
        case 222: return "'";
    }
    return "Key " + string(_k);
}

/// True if key _k (in set _set, action _act) is also used by another action of the same set,
/// or, for the two-player sets, anywhere in the other player's set (one keyboard, two snakes).
function key_clashes(_keys, _set, _act, _k)
{
    if (_k < 0) return false;
    var _acts = key_actions();
    var _mine = _keys[$ _set];
    for (var _i = 0; _i < array_length(_acts); _i++)
    {
        if (_acts[_i].name == _act) continue;
        if (array_contains(_mine[$ _acts[_i].name], _k)) return true;
    }
    // (Only if the other player is on the keyboard too.)
    if (set_uses_pad((_set == "p1") ? "p2" : "p1")) return false;
    var _other = _keys[$ (_set == "p1") ? "p2" : "p1"];
    for (var _i = 0; _i < array_length(_acts); _i++) if (array_contains(_other[$ _acts[_i].name], _k)) return true;
    return false;
}

/// The keys of _list as "Z / Space", for the hints on the menus.
function keys_text(_list)
{
    var _t = "";
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        if (_list[_i] < 0) continue;
        _t += ((_t != "") ? " / " : "") + key_name(_list[_i]);
    }
    return (_t == "") ? "-" : _t;
}

/// The menus' controls this step: arrows / WASD or the D-pad to move, Enter / Space / A to
/// choose, Esc / B to go back.
function menu_input()
{
    var _m =
    {
        up:    keyboard_check_pressed(vk_up)    || keyboard_check_pressed(ord("W")) || any_pad_pressed(gp_padu) || touch_key("up"),
        down:  keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S")) || any_pad_pressed(gp_padd) || touch_key("down"),
        left:  keyboard_check_pressed(vk_left)  || keyboard_check_pressed(ord("A")) || any_pad_pressed(gp_padl) || touch_key("left"),
        right: keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || any_pad_pressed(gp_padr) || touch_key("right"),
        ok:    menu_confirm(),
        back:  keyboard_check_pressed(vk_escape) || any_pad_pressed(gp_face2) || touch_key("back"),
    };
    return _m;
}
