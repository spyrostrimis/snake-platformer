/// CHRISTMAS TIME: everything Christmassy in the game, kept apart from the rest of it.
///
/// *** THE SWITCH ***  XMAS_MODE below:
///     "auto"  on by itself every year from 1 December to 6 January (this PC's date), off after it
///     "on"    always on
///     "off"   always off
/// While it's off, the game is exactly as it is without Christmas.
///
/// While it's on, the title screen is decorated and its menu has CHRISTMAS TIME: two players on
/// this PC, or online (see scr_xmas_net), in WINTER WONDERLAND (the room rm_winter_wonderland). Only that game has phrases, the
/// snakes' hats and the rest: xmas_start lends obj_game what it needs (its level, the snakes with
/// hats, the phrases) and xmas_end gives everything back, on every way back to the title. The
/// phrases never touch the word list, the WORDS page or the unlocked words.
///
/// CHRISTMAS TIME also has the HISS-MAS GAMES, where the snakes play against each other: see
/// scr_xmas_games (the menus), scr_xmas_race (the snowboard race), scr_xmas_word (the word contest),
/// scr_xmas_snow (the snowball duel), scr_xmas_gods (the temple heist), scr_xmas_skate and scr_xmas_hockey (the skating races and the hockey match), and scr_xmas_race_net, scr_xmas_word_net, scr_xmas_snow_net, scr_xmas_gods_net and scr_xmas_skate_net (the same online).
///
/// What belongs to Christmas: these scripts, scr_xmas_net, the "Christmas" folder in the Asset Browser
/// (obj_xmas_*, spr_xmas_*, ts_xmas*, the room), mus_xmas*.ogg and mus_toyland.ogg. The rest of the game only calls:
///     obj_game Create     xmas_init, xmas_clear_music
///     obj_game Step       xmas_music_step, xmas_clear_music, xmas_menu_items, xmas_menu_step, xmas_snakes_step, xmas_games_menu_step,
///                         xmas_keys_back, xmas_online_back, xmas_room_step, xmas_race_step,
///                         xmas_word_step, xmas_snow_step, xmas_gods_step, xmas_skate_step, xmas_event_net_idle,
///                         xmas_victory_step, xmas_outro_step, xmas_credits_step
///     obj_player Step     xmas_snake_step
///     obj_game Draw GUI   xmas_menu_items, xmas_draw_title, xmas_menu_draw, xmas_snakes_draw, xmas_room_draw, xmas_draw_phrase,
///                         xmas_shown_word, xmas_draw_victory, xmas_games_menu_draw, xmas_race_draw,
///                         xmas_word_draw, xmas_snow_draw, xmas_gods_draw, xmas_skate_draw, xmas_draw_credits, xmas_outro_draw
#macro XMAS_MODE "auto"
#macro XMAS_MAX_WRONG 7         // the most wrong letters in Winter Wonderland
#macro XMAS_SONG "snagman_mb.ogg"      // the song of the CHRISTMAS TIME screen (see xmas_song)
#macro XMAS_SONG_GAIN 0.6       // it's recorded louder than the game's own tunes
#macro XMAS_END_SONG "mus_toyland.ogg"     // the winners' song: the results, the ending and the credits (see xmas_music_step), played once
#macro XMAS_END_WAIT 720        // steps the ending's results stay, before the credits come by themselves
#macro OUTRO_RISE 100           // the snow on the way to the credits: steps it rises...
#macro OUTRO_HOLD 20            // ... covers the whole screen...
#macro OUTRO_FADE 90            // ... and clears again
#macro TREE_NEEDS 5             // the ornaments the big tree needs
#macro CANNON_FULL 90           // steps of holding Tongue that fill a snowball cannon's meter
#macro CANNON_WAIT 50           // steps after a shot until the cannon can be charged again
#macro CANNON_GRAVITY 0.18      // how a cannon's snowball falls

/// The phrases, one picked at random each time (never the same twice in a row).
function xmas_phrases()
{
    return ["MERRY CHRISTMAS", "LITTLE LOVE", "SANTA CLAUS", "CHRISTMAS TREE",
            "JINGLE BELLS", "MISTLETOE KISSES", "JOYFUL TIDINGS", "HAPPY HOLIDAYS"];
}

/// True if Christmas is on now (see XMAS_MODE).
function xmas_in_season()
{
    if (XMAS_MODE == "on") return true;
    if (XMAS_MODE != "auto") return false;
    var _now = date_current_datetime();
    var _m = date_get_month(_now);
    return _m == 12 || (_m == 1 && date_get_day(_now) <= 6);
}

/// Sets Christmas up. Called by obj_game at the end of its Create event, before the title's level.
function xmas_init()
{
    xmas = { on: xmas_in_season(), ready: false, playing: false, phrase: "", last: "", keep: undefined, pick: 0, row: 0, end_t: 0, outro: -1, credits: false };
    xmas_net_init();
    if (xmas.on) xmas_setup();
}

/// Makes the Christmas sounds, hats and sparks, and turns Christmas on (obj_game). In season that
/// happens at the start; out of season, only when an online friend's Christmas game begins.
function xmas_setup()
{
    xmas.on = true;
    if (xmas.ready) return;
    xmas.ready = true;

    music_loops[$ "mus_xmas.ogg"] = [24.595455, 111.868182];    // (printed by art_src/make_xmas_music.py)
    music_loops[$ "mus_xmas_wonderland.ogg"] = [49.380000, 94.734271];
    music_loops[$ "mus_xmas_race.ogg"] = [8.279979, 93.611896];
    music_loops[$ "mus_xmas_word.ogg"] = [9.760000, 95.093271];
    music_loops[$ "mus_xmas_ice.ogg"] = [5.720000, 167.174896];
    music_loops[$ "mus_xmas_gods.ogg"] = [50.980000, 175.215354];
    xmas.sfx =
    {
        // Jingle Bells, a note a bell.
        notes: [sfx_notes([1319], "triangle", 0.5, 0.35), sfx_notes([1568], "triangle", 0.5, 0.35),
                sfx_notes([1047], "triangle", 0.5, 0.35), sfx_notes([1175], "triangle", 0.5, 0.35)],
        tune: [0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 0],
        hoho: sfx_notes([165, 131, 165, 131, 147, 110], "saw", 0.95, 0.22),
        jingle: sfx_notes([2637, 3136, 2637, 3136, 2637, 3136, 2637, 3136], "triangle", 0.7, 0.12),
        kiss: sfx_sweep(700, 2100, "sine", 0.16, 0.35),
        boom: sfx_sweep(0, 0, "noise", 0.45, 0.16),
        whizz: sfx_sweep(500, 1900, "sine", 0.4, 0.08),
        cannon: sfx_sweep(320, 60, "triangle", 0.28, 0.6),
        glass: sfx_notes([3136, 2349, 3951, 2093, 2794, 1760], "triangle", 0.3, 0.3),
        howl: sfx_sweep(150, 560, "saw", 1.1, 0.24),
        bell: xmas_bell_sound(),
        magic: sfx_notes([784, 988, 1175, 1568, 1976, 2349], "triangle", 0.6, 0.3),
        // The snowboard race: a present is a snowball, a gust or a blizzard; and what they do.
        got_ball: sfx_notes([330, 523, 330, 523], "sine", 0.36, 0.45),
        got_gust: sfx_notes([1047, 1319, 1568, 2093, 2637, 3136], "square", 0.3, 0.1),
        got_storm: xmas_wind_sound(0.8, 0.5),
        storm: xmas_wind_sound(1.8, 0.7),
        snip: sfx_notes([2100, 1100, 500], "saw", 0.12, 0.12),
        scrape: sfx_sweep(0, 0, "noise", 0.22, 0.3),
    };
    // A firework's sparks: far and slow to fall.
    xmas.pt_fire = part_type_create();
    part_type_shape(xmas.pt_fire, pt_shape_star);
    part_type_size(xmas.pt_fire, 0.16, 0.34, -0.004, 0);
    part_type_speed(xmas.pt_fire, 1.5, 5.5, -0.07, 0);
    part_type_direction(xmas.pt_fire, 0, 360, 0, 0);
    part_type_gravity(xmas.pt_fire, 0.04, 270);
    part_type_alpha3(xmas.pt_fire, 1, 0.9, 0);
    part_type_blend(xmas.pt_fire, true);
    part_type_life(xmas.pt_fire, 40, 75);

    // The snakes again, with hats: copies, so the ordinary snakes never wear one.
    xmas.snakes = [];
    for (var _i = 0; _i < array_length(snakes); _i++)
    {
        var _s = variable_clone(snakes[_i], 0);
        _s.bare_head = _s.head;
        _s.head = xmas_hat_sprite(_s.head, _i, 3, -15, 8, 0.78);
        _s.ball = xmas_hat_sprite(_s.ball, _i, 2, -22, 0, 0.8);
        array_push(xmas.snakes, _s);
    }
    xmas_games_setup();

    // Every way back to the title goes through load_level(0, false): Christmas ends there, and the
    // title shows Winter Wonderland behind it.
    xmas.load_level = load_level;
    load_level = function(_i, _with_player)
    {
        // (Online, the one view may still be zoomed out: see obj_xmas_ctrl.)
        if (!split_on) camera_set_view_size(view_camera[0], 640, 360);
        if (!_with_player)
        {
            xmas_end();
            var _levels = levels;
            levels = [rm_winter_wonderland];
            xmas.load_level(0, false);
            levels = _levels;
            play_music("mus_xmas.ogg");
        }
        else xmas.load_level(_i, true);
        if (xmas.playing || !_with_player) xmas_level_made(_with_player);
    };
}

/// CHRISTMAS TIME was chosen (on this PC, or by the host in an online room): two players play
/// Winter Wonderland.
function xmas_start()
{
    with (obj_game)
    {
        xmas_end();
        xmas_lend();
        players_n = 2;
        new_game(0);
    }
}

/// Lends obj_game all that the Christmas game needs (until xmas_end).
function xmas_lend()
{
    with (obj_game)
    {
        xmas.keep =
        {
            levels: levels, level_names: level_names, snakes: snakes, last_word: last_word,
            next_word: next_word, unlock_word: unlock_word, say: say, boss_start: boss_start,
        };
        xmas.playing = true;
        xmas.end_t = 0;
        levels = [rm_winter_wonderland];
        level_names = ["WINTER WONDERLAND"];
        snakes = xmas.snakes;

        // A random phrase. The rules of the game take it without its space, as one long word.
        next_word = function(_level)
        {
            var _all = xmas_phrases();
            do { xmas.phrase = _all[irandom(array_length(_all) - 1)]; } until (xmas.phrase != xmas.last);
            xmas.last = xmas.phrase;
            return string_replace_all(xmas.phrase, " ", "");
        };
        unlock_word = function() {};        // (a phrase is never used up, and never on the WORDS page)
        say = function(_text, _frames = 150, _p = undefined)
        {
            _text = string_replace_all(_text, word, xmas.phrase);
            // (Winter Wonderland has a bell instead of a door.)
            _text = string_replace(_text, "OPEN THE DOOR", "RING THE GREAT BELL");
            _text = string_replace(_text, "THE DOOR IS OPEN", "RING THE GREAT BELL");
            _text = string_replace(_text, "LOCKED!", "THE BELL IS SILENT!");
            xmas.keep.say(string_replace_all(_text, "WORD", "PHRASE"), _frames, _p);
        };
        boss_start = function(_b)
        {
            play_music(_b.music);
            xmas_clear();
            say("WATCH OUT! IT'S " + _b.boss_name + "!", 150);
            say((_b.object_index == obj_xmas_boss) ? "HE GUARDS A PRESENT..." : "HE HOLDS THE LAST LETTER!", 120);
        };
    }
}

/// Gives back all that xmas_lend lent. (Safe to call at any time.)
function xmas_end()
{
    with (obj_game)
    {
        xmas.playing = false;
        if (is_undefined(xmas.keep)) return;
        var _names = variable_struct_get_names(xmas.keep);
        for (var _i = 0; _i < array_length(_names); _i++) variable_instance_set(id, _names[_i], xmas.keep[$ _names[_i]]);
        xmas.keep = undefined;
        pl = [];
    }
}

/// A great bell's stroke: a deep note and the higher ones that ring along with it.
function xmas_bell_sound()
{
    var _n = floor(SFX_RATE * 2.4);
    var _buffer = buffer_create(_n * 2, buffer_fixed, 2);
    var _f = [110, 220, 264, 330, 440], _a = [0.3, 0.28, 0.2, 0.14, 0.1];
    for (var _i = 0; _i < _n; _i++)
    {
        var _t = _i / SFX_RATE, _v = 0;
        for (var _k = 0; _k < 5; _k++) _v += _a[_k] * sin(_t * _f[_k] * 2 * pi) * exp(-_t * (1.2 + _k * 0.7));
        buffer_write(_buffer, buffer_s16, round(_v * min(1, _i / 60) * min(1, (_n - _i) / 2000) * 0.75 * 32767));
    }
    return { sound: audio_create_buffer_sound(_buffer, buffer_s16, SFX_RATE, 0, _n * 2, audio_mono), buffer: _buffer };
}

/// The wind of a blizzard: it swells and dies down, with a whistle in it.
function xmas_wind_sound(_seconds, _volume)
{
    var _n = floor(SFX_RATE * _seconds);
    var _buffer = buffer_create(_n * 2, buffer_fixed, 2);
    var _low = 0, _phase = 0;
    for (var _i = 0; _i < _n; _i++)
    {
        var _t = _i / _n, _env = sin(_t * pi);
        _low += (random_range(-1, 1) - _low) * (0.06 + 0.16 * _env);
        _phase += (650 + 500 * _env + 60 * sin(_t * _seconds * 40)) / SFX_RATE;
        var _v = _low * 1.6 + 0.16 * sin(_phase * 2 * pi);
        buffer_write(_buffer, buffer_s16, round(clamp(_v * _env * _volume, -1, 1) * 32767));
    }
    return { sound: audio_create_buffer_sound(_buffer, buffer_s16, SFX_RATE, 0, _n * 2, audio_mono), buffer: _buffer };
}

/// Makes _obj at (_x, _y) as a part of the level: it goes away with the level.
function xmas_make(_x, _y, _obj, _vars = {}, _depth = undefined)
{
    var _i = is_undefined(_depth) ? instance_create_layer(_x, _y, "Instances", _obj, _vars) : instance_create_depth(_x, _y, _depth, _obj, _vars);
    array_push(obj_game.room_things, _i);
    return _i;
}

/// Winter Wonderland was just built (for a game, or as the title's scenery).
function xmas_level_made(_with_player)
{
    with (obj_game)
    {
        xmas_make(0, 0, obj_xmas_back, {}, 995);
        xmas_make(0, 0, obj_xmas_ctrl, {}, -700);
        // (The title's view starts where the slide ends: before that there's only the hill.)
        if (!_with_player) { with (obj_xmas_slide) other.title_pan = max(other.title_pan, x2); return; }
        // The boss of the secret place isn't placed in the room itself: then it would hold a letter.
        with (obj_xmas_arena)
        {
            var _w = 32 * image_xscale, _floor = y + 32 * image_yscale;
            var _b = xmas_make(x + _w * 0.6, _floor - 80, obj_xmas_boss);
            _b.arena_x1 = x + 50;
            _b.arena_x2 = x + _w - 50;
            _b.net_id = XNET_BOSS_ID;
        }
        xmas.peer_tick = -1;
        // (Online, the joiner has the host's letters.)
        if (xmas_net_joiner()) return;
        // Not too many wrong letters.
        var _wrong = [];
        with (obj_letter) if (!word_has_letter(other.word, ch)) array_push(_wrong, id);
        _wrong = array_shuffle(_wrong);
        while (array_length(_wrong) > XMAS_MAX_WRONG) instance_destroy(array_pop(_wrong));
    }
}

/// A copy of a snake's sprite with a hat on every frame. _hat: 0 red, 1 green; the hat's middle is
/// (_dx, _dy) from the sprite's origin, turned _angle, at size _scale.
function xmas_hat_sprite(_spr, _hat, _dx, _dy, _angle, _scale)
{
    var _pad = 26;
    var _w = sprite_get_width(_spr) + _pad * 2, _h = sprite_get_height(_spr) + _pad * 2;
    var _xo = sprite_get_xoffset(_spr) + _pad, _yo = sprite_get_yoffset(_spr) + _pad;
    var _surf = surface_create(_w, _h);
    var _new = -1;
    for (var _f = 0; _f < sprite_get_number(_spr); _f++)
    {
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        gpu_set_blendmode_ext(bm_one, bm_zero);
        draw_sprite(_spr, _f, _xo, _yo);
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
        draw_sprite_ext(spr_xmas_hat, _hat, _xo + _dx, _yo + _dy, _scale, _scale, _angle, c_white, 1);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        if (_f == 0) _new = sprite_create_from_surface(_surf, 0, 0, _w, _h, false, false, _xo, _yo);
        else sprite_add_from_surface(_new, _surf, 0, 0, _w, _h, false, false);
    }
    surface_free(_surf);
    return _new;
}

/// Plays one of the Christmas sounds.
function xmas_sfx(_name) { obj_game.play_sfx(obj_game.xmas.sfx[$ _name]); }

/// A firework goes off at (_x, _y).
function xmas_firework(_x, _y, _quiet = false)
{
    var _g = obj_game;
    var _hue = irandom(255);
    part_particles_create_colour(_g.ps, _x, _y, _g.xmas.pt_fire, make_colour_hsv(_hue, 190, 255), 34);
    part_particles_create_colour(_g.ps, _x, _y, _g.xmas.pt_fire, make_colour_hsv((_hue + 90) mod 256, 120, 255), 16);
    if (!_quiet) xmas_sfx("boom");
}

/// _text in dancing letters of every colour, centred on (_x, _y); only the first _shown of them.
function xmas_rainbow_text(_x, _y, _text, _scale, _shown = 999, _alpha = 1)
{
    draw_set_font(obj_game.font_hud);
    var _t = obj_game.frame;
    var _lx = _x - string_width(_text) * _scale / 2;
    for (var _i = 1; _i <= min(_shown, string_length(_text)); _i++)
    {
        var _ch = string_char_at(_text, _i);
        var _cw = string_width(_ch) * _scale;
        var _col = make_colour_hsv((_i * 23 + _t * 3) mod 256, 170, 255);
        hud_text(_lx + _cw / 2, _y + sin(_t * 0.12 + _i * 0.6) * 6 * _scale, _ch, _scale, fa_center, _col, _alpha);
        _lx += _cw;
        draw_set_font(obj_game.font_hud);
    }
}

/// A string of Christmas lights from (_x1, _y1) to (_x2, _y2), hanging _sag lower in the middle.
function xmas_lights(_x1, _y1, _x2, _y2, _sag, _n, _size = 3)
{
    static _cols = [make_colour_rgb(255, 70, 80), make_colour_rgb(255, 216, 74), make_colour_rgb(80, 220, 120), make_colour_rgb(90, 184, 255), make_colour_rgb(255, 138, 216)];
    var _px = _x1, _py = _y1;
    for (var _i = 1; _i <= _n; _i++)
    {
        var _k = _i / _n;
        var _nx = lerp(_x1, _x2, _k), _ny = lerp(_y1, _y2, _k) + _sag * 4 * _k * (1 - _k);
        draw_set_colour(make_colour_rgb(16, 60, 40));
        draw_line_width(_px, _py, _nx, _ny, 1.5);
        _px = _nx;
        _py = _ny;
        if (_i == _n) break;
        var _on = ((_i + obj_game.frame div 20) mod 3) != 0;
        var _c = _cols[_i mod 5];
        if (_on)
        {
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.3);
            draw_circle_colour(_nx, _ny + _size, _size * 3, _c, c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        draw_set_colour(_on ? _c : merge_colour(_c, c_black, 0.55));
        draw_circle(_nx, _ny + _size, _size, false);
    }
    draw_set_colour(c_white);
}

// ---------- The title screen ----------

/// The main menu's items _items, with CHRISTMAS TIME after 2 PLAYERS while Christmas is on.
function xmas_menu_items(_items)
{
    if (obj_game.xmas.on) array_insert(_items, 2, "CHRISTMAS TIME");
    return _items;
}

/// The main menu's Christmas decorations (before its items are drawn).
function xmas_draw_title()
{
    var _g = obj_game;
    if (!_g.xmas.on) return;
    var _t = _g.frame;
    for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
    // The snakes in their hats, either side of the menu.
    for (var _i = 0; _i < 2; _i++)
    {
        var _s = _g.xmas.snakes[_i];
        var _x = (_i == 0) ? 112 : 528;
        var _bob = abs(sin(_t * 0.07 + _i * 1.5)) * 12;
        draw_sprite_ext(_s.head, ((_t + _i * 70) mod 150 < 10) ? 1 : 0, _x, 262 - _bob, (_i == 0) ? 2 : -2, 2, sin(_t * 0.07 + _i) * 6, c_white, 1);
    }
    var _says = ["HO HO HO!", "HISS-MAS TIME!", "SNOW WAY!", "MERRY HISS-MAS!"];
    var _n = (_t div 150) mod 4;
    speech_bubble((_n mod 2 == 0) ? 112 : 528, 216, _says[_n], make_colour_rgb(190, 30, 50));
    // A hat on the logo's first letter.
    draw_sprite_ext(spr_xmas_hat, 0, 102, 48 + sin(_t * 0.04) * 4, 1.5, 1.5, 14, c_white, 1);
}

/// The Christmas pages, in their order (names as in obj_game's menu_page):
///     xmas            CHRISTMAS TIME: on this PC, or online. Esc: the main menu
///     (online)        the game's own online page: host a room, or join one
///     xmas_snakes     who plays which snake, keyboard or controller, change the keys
///     xmas_pick       WHERE TO? Winter Wonderland or the Hiss-mas Games. Esc: the main menu
///     xmas_games      the cards of the Hiss-mas Games
/// Esc goes back to the page before, but from WHERE TO? to the main menu. The last three are the same
/// online: they show in the room once both PCs are linked (see "The pages in a room" in scr_xmas_net).
/// This is the one shown now ("" if it's none of them).
function xmas_page()
{
    var _g = obj_game;
    if (_g.state == "online") return (_g.online_mode == "room") ? _g.xmas.room_page : "";
    return (_g.state == "title" && string_pos("xmas", _g.menu_page) == 1) ? _g.menu_page : "";
}

/// Goes to Christmas page _page: in the room if this is one, or on this PC.
function xmas_page_go(_page)
{
    with (obj_game)
    {
        xmas.note_t = 0;
        if (state == "online") { xmas.room_page = _page; play_sfx(sfx.select); }
        else menu_go(_page);
    }
}

/// The snake of the first player (online, the host): 0 Peto, 1 Sockee.
function xmas_first_snake() { return xmas_net_joiner() ? obj_game.net_lobby_c : obj_game.character; }

/// The song of the first pages, if this PC has it: the file goes in the game's save folder (it isn't
/// in the project). Without it, the title's tune goes on.
function xmas_song()
{
    with (obj_game)
    {
        if (!file_exists(XMAS_SONG)) return;
        play_music(XMAS_SONG);
        if (music_id != -1) audio_sound_gain(music_id, music_gain() * XMAS_SONG_GAIN, 0);
    }
}

/// The Christmas music file _file, or the title's Christmas tune if this copy of the game doesn't have it.
function xmas_tune(_file) { return file_exists(_file) ? _file : "mus_xmas.ogg"; }

/// The music when a level is done, or the game is won: in Winter Wonderland the winners' song.
function xmas_clear_music()
{
    with (obj_game) { if (xmas.playing) play_music(XMAS_END_SONG, false); else play_music("mus_clear.ogg"); }
}

/// Every step (obj_game): the winners' song plays, once, in the credits (at Christmas) and on the results of the
/// Hiss-mas Games, on this PC and online. After them the Christmas tune comes back.
function xmas_music_step()
{
    with (obj_game)
    {
        if (!xmas.on) return;
        var _ev = xmas_event_now();
        if (state == "credits" || (is_struct(_ev) && _ev.phase == "over")) play_music(XMAS_END_SONG, false);
        // (In Winter Wonderland it goes on until the credits: see xmas_clear_music.)
        else if (music_file == XMAS_END_SONG && state != "clear" && state != "victory" && is_undefined(_ev)) play_music("mus_xmas.ogg");
    }
}

/// True on a phone or a tablet that isn't online: one player, and only the computer to play with (see scr_xmas_cpu).
/// So no Winter Wonderland, and of the Hiss-mas Games only those with cpu: true.
function xmas_alone() { return touch_device() && obj_game.net_mode == ""; }

/// The CHRISTMAS TIME page: Up / Down chooses this PC or online, Enter goes on.
function xmas_menu_step(_menu)
{
    with (obj_game)
    {
        xmas_song();
        // (The browser version has no online play.)
        if (web_build()) xmas.pick = 0;
        if ((_menu.up || _menu.down) && !web_build()) { xmas.pick = 1 - xmas.pick; play_sfx(sfx.select); }
        else if (_menu.ok)
        {
            xmas_sfx("jingle");
            if (xmas.pick == 0) { xmas.row = 0; menu_go("xmas_snakes"); }
            else xmas_go_online();
        }
        else if (_menu.back) { menu_go("main"); play_music("mus_xmas.ogg"); }
    }
}

/// The game's own online page. Its room has the Christmas pages (see scr_xmas_net).
function xmas_go_online()
{
    with (obj_game)
    {
        xmas.from_page = true;
        xmas.room = XROOM_WONDERLAND;
        state = "online";
        online_mode = "menu";
        play_music("mus_xmas.ogg");
    }
}

function xmas_menu_draw()
{
    with (obj_game)
    {
        var _hint = make_colour_rgb(190, 210, 255);
        var _blink = (frame div 25) mod 2 == 0;
        xmas_page_back();
        xmas_rainbow_text(320, 30, "CHRISTMAS TIME", 0.85);
        body_text(320, 70, (web_build() && touch_device()) ? "Compete in the HISS-MAS GAMES!" : "Save WINTER WONDERLAND together, or compete in the HISS-MAS GAMES!", c_white, fa_center);
        for (var _i = 0; _i < 2; _i++)
        {
            var _s = (_i == 0) ? 2.4 : -2.4;
            draw_sprite_ext(xmas.snakes[_i].head, 0, 250 + _i * 140, 152 - abs(sin(frame * 0.07 + _i * 1.5)) * 8, _s, 2.4, 0, c_white, 1);
        }
        var _where = [touch_device() ? "PLAY AGAINST ARI" : (web_build() ? "PLAY HERE" : "PLAY ON THIS PC"), "PLAY ONLINE WITH A FRIEND"];
        for (var _i = 0; _i < (web_build() ? 1 : 2); _i++)
        {
            var _on = (_i == xmas.pick);
            touch_item(120, 194 + _i * 32, 520, 226 + _i * 32, _i, xmas.pick);
            hud_text(320, 200 + _i * 32, _where[_i], 0.6, fa_center, _on ? (_blink ? c_white : make_colour_rgb(255, 230, 120)) : make_colour_rgb(150, 160, 200));
            if (_on) for (var _k = -1; _k <= 1; _k += 2) draw_sprite_ext(spr_xmas_ornament, _i, 320 + _k * 222, 203 + _i * 32, 0.8, 0.8, 0, c_white, 1);
        }
        body_text(320, 272, (xmas.pick == 0) ? (touch_device() ? "You against the computer: Ari, Peto's bad eldest cousin." : "Two players on this PC: with one keyboard, or with controllers.") : "Two players on two PCs or phones: host a room, or join your friend's.", _hint, fa_center);
        body_text(320, 300, "Psst... Santa isn't the only one who fits down a chimney.", make_colour_rgb(255, 210, 120), fa_center);
        body_text(320, 330, touch_hint("Up / Down: choose    " + xmas_hint_key("Enter", "A") + ": OK    " + xmas_hint_key("Esc", "B") + ": main menu"), _hint, fa_center);
    }
}

/// The lines of the page "xmas_snakes": the snakes (online, only the host has this one), the controls
/// of each player on this PC, and the way to the Controls page.
function xmas_snakes_rows()
{
    if (xmas_alone()) return ["snakes"];
    if (obj_game.net_mode == "") return ["snakes", "p1", "p2", "keys"];
    return xmas_net_joiner() ? ["p1", "keys"] : ["snakes", "p1", "keys"];
}

/// One step of the page "xmas_snakes" (obj_game). Online, each player has it for their own controls;
/// the host's Enter goes on for both.
function xmas_snakes_step(_menu)
{
    with (obj_game)
    {
        if (net_mode == "") xmas_song();
        var _rows = xmas_snakes_rows(), _n = array_length(_rows);
        xmas.row = min(xmas.row, _n - 1);
        var _row = _rows[xmas.row];
        if (_menu.up || _menu.down) { xmas.row = (xmas.row + (_menu.down ? 1 : _n - 1)) mod _n; play_sfx(sfx.select); }
        else if (_menu.left || _menu.right)
        {
            if (_row == "keys") return;
            if (_row == "snakes") character = 1 - character;
            else
            {
                settings.devices[$ _row] = set_uses_pad(_row) ? "keyboard" : "pad";
                settings_save(settings);
            }
            play_sfx(sfx.select);
        }
        else if (_menu.ok)
        {
            if (_row == "keys")
            {
                // The game's own Controls page (xmas_keys_back brings it back here).
                xmas.keys_from = (net_mode == "") ? "title" : "online";
                keys_set = 0;
                keys_row = 0;
                keys_col = 0;
                keys_wait = false;
                keys_note = "";
                menu_go("keys");
            }
            else if (!xmas_net_joiner()) { xmas_sfx("jingle"); xmas_page_go(xmas_alone() ? "xmas_games" : "xmas_pick"); }
        }
        else if (_menu.back)
        {
            if (net_mode == "") menu_go("xmas");
            else { play_sfx(sfx.select); xmas_room_leave(); }
        }
    }
}

/// Esc on the Controls page: back to the page "xmas_snakes" if that's where it was opened. False if not.
function xmas_keys_back()
{
    with (obj_game)
    {
        var _from = xmas.keys_from;
        xmas.keys_from = "";
        if (_from == "") return false;
        menu_go("xmas_snakes");
        // (In a room, the host may have gone on to another page meanwhile: that one shows then.)
        if (_from == "online") { state = "online"; online_mode = "room"; }
        return true;
    }
}

function xmas_snakes_draw()
{
    with (obj_game)
    {
        var _hint = make_colour_rgb(190, 210, 255), _gold = make_colour_rgb(255, 230, 120), _green = make_colour_rgb(160, 255, 140);
        var _blink = (frame div 25) mod 2 == 0;
        var _online = net_mode != "", _join = xmas_net_joiner(), _first = xmas_first_snake();
        xmas_page_back();
        xmas_rainbow_text(320, 26, (_online || xmas_alone()) ? "PICK YOUR SNAKE" : "PICK YOUR SNAKES", 0.8);
        if (_online) xmas_room_draw_link(62);
        else body_text(320, 62, xmas_alone() ? "Who will teach Ari a lesson?" : "Who plays which snake, and with what?", c_white, fa_center);
        for (var _i = 0; _i < 2; _i++)
        {
            var _mine = !_online || _i == my_pid;
            var _sn = xmas.snakes[(_i == 0) ? _first : (xmas_alone() ? ARI : 1 - _first)], _x = 180 + _i * 280;
            var _ks = (_online || _i == 0) ? "p1" : "p2";
            draw_sprite_ext(_sn.head, 0, _x, 122 + sin(frame * 0.1 + _i * 3) * 3, 1.9, 1.9, 0, _mine ? c_white : make_colour_rgb(190, 190, 215), 1);
            hud_text(_x, 152, (_online ? (_mine ? "YOU: " : "FRIEND: ") : (xmas_alone() ? ((_i == 0) ? "YOU: " : "") : "P" + string(_i + 1) + " ")) + _sn.name, 0.48, fa_center, _sn.colour);
            if (_i == 1 && xmas_alone()) { body_text(_x, 186, "Peto's bad eldest cousin", _hint, fa_center); continue; }
            if (!_mine) { body_text(_x, 186, "Your friend chooses their own controls.", _hint, fa_center); continue; }
            body_text(_x, 172, "Move: " + act_text(_ks, "left") + ", " + act_text(_ks, "right") + "    Down: " + act_text(_ks, "down"), c_white, fa_center);
            body_text(_x, 188, "Jump: " + act_text(_ks, "jump") + "    Tongue: " + act_text(_ks, "tongue") + "    Parry: " + act_text(_ks, "parry"), c_white, fa_center);
            body_text(_x, 204, "Roll (hold): " + act_text(_ks, "roll") + "    Boost: " + act_text(_ks, "boost"), c_white, fa_center);
            if (xmas_pad_missing(_i)) body_text(_x, 220, (array_length(gamepads_connected()) == 0) ? "No controller is plugged in." : "Only one controller is plugged in.", make_colour_rgb(255, 170, 120), fa_center);
        }

        // The lines to choose from.
        var _rows = xmas_snakes_rows();
        for (var _i = 0; _i < array_length(_rows); _i++)
        {
            var _on = _i == xmas.row, _y = 240 + _i * 20, _text = "";
            switch (_rows[_i])
            {
                case "snakes": _text = (_online || xmas_alone()) ? "YOUR SNAKE: " + xmas.snakes[_first].name : "SWAP SNAKES"; break;
                case "keys":   _text = "CHANGE KEYS"; break;
                default:       _text = (_online ? "PLAY WITH: " : ((_rows[_i] == "p1") ? "PLAYER 1: " : "PLAYER 2: ")) + (set_uses_pad(_rows[_i]) ? "CONTROLLER" : "KEYBOARD");
            }
            hud_text(320, _y, _text, 0.42, fa_center, _on ? _gold : make_colour_rgb(150, 160, 200));
            if (!_on || _rows[_i] == "keys") continue;
            title_arrow(196, _y + 8, -1, _blink ? c_white : _hint);
            title_arrow(444, _y + 8, 1, _blink ? c_white : _hint);
        }
        var _enter = (_rows[min(xmas.row, array_length(_rows) - 1)] == "keys") ? "change the keys" : "go on";
        if (_join && _enter == "go on") _enter = "";
        if (_join) body_text(320, 290, "Your friend (the host) goes on when you're both ready.", _green, fa_center);
        if (_online) body_text(320, 312, touch_hint("Space: wave (you " + string(net.waves_out) + ", your friend " + string(net.waves_in) + ")    T: chat"), _hint, fa_center);
        if (xmas_alone()) body_text(320, 330, "Left / Right: change    OK: go on    BACK: back", _hint, fa_center);
        else body_text(320, 330, "Up / Down: choose    Left / Right: change    " + ((_enter == "") ? "" : xmas_hint_key("Enter", "A") + ": " + _enter + "    ") + xmas_hint_key("Esc", "B") + (_online ? ": leave the room" : ": back"), _hint, fa_center);
    }
}

// ---------- During the Christmas game ----------

/// What snake _p sits in: the sleigh or a snowball cannon (noone: nothing).
function xmas_seat_of(_p)
{
    if (!variable_instance_exists(_p, "xmas_seat")) _p.xmas_seat = noone;
    if (_p.xmas_seat != noone && !instance_exists(_p.xmas_seat)) _p.xmas_seat = noone;
    return _p.xmas_seat;
}

/// One step of this snake (obj_player) where Christmas has it: in the sleigh, at a cannon, or
/// waiting while the Great Bell rings. Returns true when it took over the step, so the normal
/// running and jumping don't happen. (_in: its controls.)
function xmas_snake_step(_in)
{
    var _g = obj_game;
    if (!_g.xmas.playing) return false;
    var _scene = false;
    with (obj_xmas_ctrl) if (scene_t > 0) _scene = true;
    if (_scene)
    {
        invuln = max(invuln, 2);
        if (xmas_seat_of(id) != noone || snug != "" || sling != "") return true;
        vx = 0;
        ball = false;
        boost_t = 0;
        tongue_t = 0;
        tongue_len = 0;
        vy = min(vy + gravity_pull, fall_max);
        entity_move();
        update_body();
        return true;
    }
    var _seat = xmas_seat_of(id);
    if (_seat != noone) return _seat.ride(id, _in);
    // Tongue at a free cannon: climb on (until the tree is done).
    with (obj_xmas_bigtree) if (done) return false;
    if (!_in.tongue || !on_ground || snug != "" || sling != "" || _in.roll_held) return false;
    var _free = noone;
    with (obj_xmas_cannon) if (gunner == noone || !instance_exists(gunner)) if (abs(x - other.x) < 60 && abs(y - other.y) < 50) _free = id;
    if (_free == noone) return false;
    _free.mount(id);
    return true;
}

/// The word as it's shown: the phrase with its space in the Christmas game.
function xmas_shown_word(_word) { return obj_game.xmas.playing ? obj_game.xmas.phrase : _word; }

/// Draws the phrase on a snake's HUD (its part of the screen starts at _oy): a bubble a letter,
/// with a gap between the words. False when it isn't the Christmas game (then the game draws its word).
function xmas_draw_phrase(_oy)
{
    var _g = obj_game;
    if (!_g.xmas.playing) return false;
    var _text = _g.xmas.phrase;
    var _n = string_length(_text);
    var _step = 24, _gap = 14;
    var _x = 324 - ((_n - 1) * _step + _gap) / 2 + _step / 2;
    for (var _i = 1; _i <= _n; _i++)
    {
        var _ch = string_char_at(_text, _i);
        if (_ch == " ") { _x += _gap; continue; }
        var _found = letter_is_guessed(_g.guessed, _ch);
        draw_sprite_ext(spr_orb, 0, _x, _oy + 22, 0.67, 0.67, 0, _found ? make_colour_hsv((_i * 23) mod 256, 90, 255) : make_colour_rgb(90, 100, 140), 1);
        hud_text(_x, _oy + 13, _found ? _ch : "?", 0.4, fa_center, _found ? c_white : make_colour_rgb(160, 170, 210));
        _x += _step;
    }
    return true;
}

/// The end of the Christmas game, in place of the usual victory screen. False if it isn't one.
function xmas_draw_victory()
{
    var _g = obj_game;
    if (!_g.xmas.playing) return false;
    draw_set_colour(make_colour_rgb(20, 10, 50));
    draw_set_alpha(0.55);
    draw_rectangle(0, 0, 640, 360, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
    xmas_rainbow_text(320, 74, _g.xmas.phrase + "!", 1);
    body_text(320, 126, "Peto and Sockee saved Winter Wonderland. Time for hot chocolate!", c_white, fa_center);
    for (var _k = 0; _k < array_length(_g.pl); _k++)
    {
        var _p = _g.pl[_k];
        var _x = 220 + _k * 200;
        draw_sprite_ext(_p.skin.head, 0, _x, 190 - abs(sin(_g.frame * 0.09 + _k * 1.6)) * 14, (_k == 0) ? 2.2 : -2.2, 2.2, sin(_g.frame * 0.09 + _k) * 7, c_white, 1);
        hud_text(_x, 226, _p.skin.name + " " + string(_p.score_now), 0.5, fa_center, _p.skin.colour);
    }
    if ((_g.frame div 25) mod 2 == 0) hud_text(320, 284, "PRESS ENTER", 0.5, fa_center);
    return true;
}

// ---------- The ending ----------
//
// After Winter Wonderland, and after the secret hockey match, while XMAS_END_SONG plays (and after the last skating race, if it's
// chosen on the page that comes then: see "The secret game" in scr_xmas_hockey): when
// the results have been up for XMAS_END_WAIT steps, snow rises over the screen, and as it clears there are the credits
// (the page ABOUT). From these, Enter or Esc goes to WHERE TO?. Online each PC does this by itself, still linked.

/// One step of the end of Winter Wonderland (obj_game). False if it isn't one: then it's the usual game's.
function xmas_victory_step(_enter)
{
    with (obj_game)
    {
        if (!xmas.playing || state != "victory") return false;
        xmas.end_t++;
        if (_enter || xmas.end_t >= XMAS_END_WAIT) xmas_outro_start();
        return true;
    }
}

/// The snow begins to rise.
function xmas_outro_start()
{
    with (obj_game)
    {
        if (xmas.outro >= 0) return;
        xmas.outro = 0;
        xmas.outro_from = state;
        xmas.outro_game = xmas.skate;
        xmas_sfx("jingle");
    }
}

/// One step of the snow (obj_game). True while it goes on: nothing else moves, and no key counts.
function xmas_outro_step()
{
    with (obj_game)
    {
        if (state != "credits") xmas.credits = false;
        if (xmas.outro < 0) return false;
        // (Online, the host may have begun another game meanwhile.)
        var _behind = xmas.outro > OUTRO_RISE;
        if (state != (_behind ? "credits" : xmas.outro_from) || (!_behind && xmas.skate != xmas.outro_game)) { xmas.outro = -1; return false; }
        xmas.outro++;
        title_pan += 0.6;
        if (xmas.outro == OUTRO_RISE + 1) xmas_outro_arrive();
        if (xmas.outro >= OUTRO_RISE + OUTRO_HOLD + OUTRO_FADE) xmas.outro = -1;
        return true;
    }
}

/// Behind the snow: the game that was played goes, and the credits come. The song goes on.
function xmas_outro_arrive()
{
    with (obj_game)
    {
        if (state == "victory")
        {
            music_hold = true;
            load_level(0, false);
            music_hold = false;
        }
        else
        {
            xmas_event_net_carry_on();
            xmas_event_net_free();
        }
        state = "credits";
        xmas.credits = true;
    }
}

/// The snow, over everything else (obj_game's Draw GUI, 640 x 360): it rises with the snakes on top, then clears.
function xmas_outro_draw()
{
    with (obj_game)
    {
        var _t = xmas.outro;
        if (_t < 0) return;
        var _white = make_colour_rgb(238, 245, 255);
        var _clear = clamp((_t - OUTRO_RISE - OUTRO_HOLD) / OUTRO_FADE, 0, 1);
        if (_t > OUTRO_RISE)
        {
            draw_set_colour(_white);
            draw_set_alpha(1 - _clear * _clear * (3 - 2 * _clear));
            draw_rectangle(-1, -1, 641, 361, false);
            draw_set_alpha(1);
        }
        else
        {
            var _k = _t / OUTRO_RISE;
            var _y = lerp(420, -70, _k * _k * (3 - 2 * _k));
            // How high the snow is at _x: drift _d (0 the far one, 1 the near one).
            var _top = function(_x, _d, _y, _t) { return _y - 26 * (1 - _d) + dsin(_x * 0.9 + _t * 1.6 + _d * 130) * 13 + dsin(_x * 2.3 - _t * 1.1 + _d * 70) * 5; };
            for (var _d = 0; _d < 2; _d++)
            {
                // (Between the drifts, so the near one hides their necks.)
                if (_d == 1) for (var _i = 0; _i < 2; _i++)
                {
                    var _sx = 225 + _i * 190, _f = (_i == 0) ? 1 : -1;
                    var _slope = point_direction(_sx - 12, _top(_sx - 12, 1, _y, _t), _sx + 12, _top(_sx + 12, 1, _y, _t));
                    draw_sprite_ext(xmas.snakes[_i].head, 2, _sx, _top(_sx, 1, _y, _t) - 24, _f * 2, 2, _slope, c_white, 1);
                }
                var _col = (_d == 0) ? make_colour_rgb(176, 204, 244) : _white;
                draw_primitive_begin(pr_trianglestrip);
                for (var _x = -8; _x <= 648; _x += 8)
                {
                    draw_vertex_colour(_x, _top(_x, _d, _y, _t), _col, 1);
                    draw_vertex_colour(_x, 440, _col, 1);
                }
                draw_primitive_end();
            }
        }
        // Flakes, thicker and thicker, then fewer again.
        draw_set_colour(c_white);
        draw_set_alpha(min(1, _t / 40) * (1 - _clear));
        for (var _i = 0; _i < 90; _i++)
        {
            var _fx = (_i * 97 + dsin(_t * 2 + _i * 40) * 14) mod 640;
            var _fy = (_i * 53 + _t * (1.6 + (_i mod 5) * 0.5)) mod 380 - 10;
            draw_circle(_fx, _fy, 1.2 + (_i mod 4) * 0.6, false);
        }
        draw_set_alpha(1);
    }
}

/// One step of the credits after the ending (obj_game). False if they were opened from the main menu.
function xmas_credits_step(_menu)
{
    with (obj_game)
    {
        if (!xmas.credits) return false;
        if (!_menu.ok && !_menu.back) return true;
        xmas.credits = false;
        xmas.note_t = 0;
        if (net_mode != "")
        {
            // Still linked: WHERE TO? is a page of the room.
            xmas.from_page = true;
            xmas.room_page = "xmas_pick";
            play_sfx(sfx.select);
            state = "online";
            online_mode = "room";
        }
        else menu_go(xmas_alone() ? "xmas_games" : "xmas_pick");
        play_music("mus_xmas.ogg");
        return true;
    }
}

/// The lights over the credits after the ending. False if they were opened from the main menu.
function xmas_draw_credits()
{
    if (!obj_game.xmas.credits) return false;
    for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
    return true;
}
