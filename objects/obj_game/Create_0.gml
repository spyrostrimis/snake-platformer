/// SNAGMAN (formerly Snake Hangman v5, "Jungle Jam"): a side-scrolling platformer tribute to
/// the 90s PC platformers, starring Peto and Sockee.
/// obj_game owns the run, the levels (grid + tilemap + layers), the camera, music and HUD.

randomise();
touch_init();     // the touch controls (phones and tablets): see scr_touch
// The GUI layer runs at the full window size; Draw GUI scales the HUD 2x and draws text sharp.
display_set_gui_size(1280, 720);
window_set_caption("SNAGMAN");
// The blank room's own black background layer would hide the sky and tiles.
var _room_bg = layer_get_id("Background");
if (_room_bg != -1) layer_destroy(_room_bg);

// ---------- Fonts: a bitmap font built from a sprite, plus a Windows system font ----------
glyphs   = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ!?.:x-/',%()+";
font_hud = font_add_sprite_ext(spr_font_hud, glyphs, true, 1);
// Windows finds the font by name; a Mac needs the path of the file (macOS comes with it), and
// "Disable file system sandbox" on in the macOS Game Options, or the game may not read it.
var _body_font = (os_type == os_macosx) ? "/System/Library/Fonts/Supplemental/Comic Sans MS Bold.ttf" : "Comic Sans MS";
// (iPhones, iPads and browsers don't have it, and body_text draws with spr_text_font there.)
font_body = (os_type == os_ios || web_build()) ? -1 : font_add(_body_font, 15, true, false, 32, 128);
// (Chat and notes draw with spr_text_font instead, which has Turkish and Greek: see scr_chat.)

// ---------- Sound ----------
sfx = sfx_init();
music_stream = -1;
music_id = -1;
music_file = "";
music_hold = false;     // true: the tune that plays goes on, whatever play_music is asked for
sound_on = true;        // M mutes and unmutes everything (the music keeps going, silently)

// ---------- Options (keys, volumes, display, developer), saved in settings.ini ----------
settings = settings_load();
if (!web_build()) window_set_fullscreen(settings.fullscreen);
window_alt_menu_off();

/// Full screen on or off (Alt+Enter anywhere, or the Options), saved right away.
toggle_fullscreen = function()
{
    settings.fullscreen = !settings.fullscreen;
    window_set_fullscreen(settings.fullscreen);
    settings_save(settings);
};

/// The music's gain for the Music volume option (0-10); silent while muted.
music_gain = function() { return sound_on ? 0.7 * settings.music / 10 : 0; };

/// Plays the music at the volume chosen in the Options (after a change there too).
apply_music_volume = function() { if (music_id != -1) audio_sound_gain(music_id, music_gain(), 0); };

play_sfx = function(_e)
{
    if (!sound_on || settings.sfx <= 0) return;
    var _snd = audio_play_sound(_e.sound, 1, false);
    audio_sound_gain(_snd, settings.sfx / 10, 0);
};

/// Streams an Ogg file from the Included Files, if it is there (the album is not in the repo).
/// _repeat: false for a song that plays once, then silence.
play_music = function(_file, _repeat = true)
{
    if (music_hold) return;
    if (_file == music_file && music_id != -1) return;
    stop_music();
    music_file = _file;
    // Muted, the music still plays (silently), so unmuting carries on where it is.
    if (_file == "" || !file_exists(_file)) return;
    music_stream = audio_create_stream(_file);
    // Each tune loops seamlessly before its ending: from its loop end back to its loop start
    // (the files have a crossfade into the loop start baked in just before the loop end).
    var _loop = music_loops[$ _file];
    if (!is_undefined(_loop))
    {
        audio_sound_loop_start(music_stream, _loop[0]);
        audio_sound_loop_end(music_stream, _loop[1]);
    }
    music_id = audio_play_sound(music_stream, 10, _repeat);
    if (!is_undefined(_loop))
    {
        audio_sound_loop_start(music_id, _loop[0]);
        audio_sound_loop_end(music_id, _loop[1]);
    }
    audio_sound_gain(music_id, music_gain(), 0);
};

/// Each tune's loop [start, end] in seconds: where it jumps back to, and from (before the
/// fade-out at its end). After the loop end, each file goes on with 3 seconds of the loop start,
/// so a late jump back (see music_loop_step) still sounds the same.
music_loops =
{
    "mus_abyss.ogg":   [57.365083, 137.995000],
    "mus_beach.ogg":   [12.055021, 166.058667],
    "mus_boss.ogg":    [19.061125, 169.920000],
    "mus_caverns.ogg": [72.662042, 177.664000],
    "mus_clear.ogg":   [68.128000, 128.128000],
    "mus_forest.ogg":  [84.778667, 147.733333],
    "mus_menu.ogg":    [23.560146, 59.114667],
    "mus_swamps.ogg":  [114.038333, 157.674667],
    "mus_volcano.ogg": [79.598229, 150.186667],
};

/// Every step: if the tune got past its loop end anyway (the loop points didn't hold), it
/// jumps back to the same place in the loop.
music_loop_step = function()
{
    if (music_id == -1 || !audio_is_playing(music_id)) return;
    var _loop = music_loops[$ music_file];
    if (is_undefined(_loop)) return;
    var _pos = audio_sound_get_track_position(music_id);
    if (_pos > _loop[1] + 0.02) audio_sound_set_track_position(music_id, _loop[0] + (_pos - _loop[1]));
};

/// The tune of level _i's area: every three levels share one (the forest, the caverns, the
/// beach, the underwater levels (Abyssal Drift), the volcano, the swamps).
area_music = function(_i)
{
    var _tunes = ["mus_forest.ogg", "mus_caverns.ogg", "mus_beach.ogg", "mus_abyss.ogg", "mus_volcano.ogg", "mus_swamps.ogg"];
    return _tunes[clamp(_i div 3, 0, array_length(_tunes) - 1)];
};

stop_music = function()
{
    if (music_id != -1) audio_stop_sound(music_id);
    if (music_stream != -1) audio_destroy_stream(music_stream);
    music_id = -1;
    music_stream = -1;
    music_file = "";
};

// ---------- Particles: GameMaker's particle system, drawn in the world ----------
ps = part_system_create();
part_system_depth(ps, -20);
room_parts = [];        // the level room's own particle systems (load_level makes them)
pt_spark = part_type_create();
part_type_shape(pt_spark, pt_shape_star);
part_type_size(pt_spark, 0.1, 0.25, -0.004, 0);
part_type_speed(pt_spark, 1, 4, -0.08, 0);
part_type_direction(pt_spark, 0, 360, 0, 0);
part_type_alpha2(pt_spark, 1, 0);
part_type_blend(pt_spark, true);
part_type_life(pt_spark, 20, 40);
pt_dust = part_type_create();
part_type_shape(pt_dust, pt_shape_cloud);
part_type_size(pt_dust, 0.08, 0.16, 0.004, 0);
part_type_speed(pt_dust, 0.3, 1.2, -0.02, 0);
part_type_direction(pt_dust, 60, 120, 0, 0);
part_type_colour1(pt_dust, make_colour_rgb(230, 220, 200));
part_type_alpha2(pt_dust, 0.8, 0);
part_type_life(pt_dust, 18, 30);
// Smoke: grey puffs drifting up (a snake out of a scorched egg, a burnt egg).
pt_smoke = part_type_create();
part_type_shape(pt_smoke, pt_shape_cloud);
part_type_size(pt_smoke, 0.1, 0.2, 0.006, 0);
part_type_speed(pt_smoke, 0.4, 1.1, -0.01, 0);
part_type_direction(pt_smoke, 75, 105, 0, 0);
part_type_colour2(pt_smoke, make_colour_rgb(120, 116, 112), make_colour_rgb(60, 58, 56));
part_type_alpha2(pt_smoke, 0.7, 0);
part_type_life(pt_smoke, 30, 50);
pt_rock = part_type_create();
part_type_shape(pt_rock, pt_shape_square);
part_type_size(pt_rock, 0.06, 0.12, 0, 0);
part_type_speed(pt_rock, 2, 5, 0, 0);
part_type_direction(pt_rock, 40, 140, 0, 0);
part_type_gravity(pt_rock, 0.3, 270);
part_type_orientation(pt_rock, 0, 360, 8, 0, false);
part_type_colour2(pt_rock, make_colour_rgb(200, 196, 220), make_colour_rgb(100, 96, 130));
part_type_life(pt_rock, 30, 50);

burst = function(_x, _y, _col, _n) { part_particles_create_colour(ps, _x, _y, pt_spark, _col, _n); };

// ---------- Run state ----------
state      = "title";   // title | credits | online | play | paused | clear | gameover | victory
clear_t    = 0;         // frames the level-clear screen has been up (see CLEAR_MIN_TIME)
#macro CLEAR_MIN_TIME 180   // the clear screen stays at least 3 s, so its tune is heard (Jump is also Space / A)
levels     = level_list();
level_names = [];       // for the Developer option "Start at level"
for (var _i = 0; _i < array_length(levels); _i++) array_push(level_names, level_name_of(levels[_i]));

// ---------- The title menus ----------
// While state is "title", menu_page says which menu shows:
//   main    : 1 PLAYER, 2 PLAYERS, WORDS, OPTIONS, ABOUT, QUIT GAME
//   solo    : one player picks Peto or Sockee
//   duo     : 2 PLAYERS: local (one PC) or online (not in the browser version, which goes straight to local)
//   local   : two players on one PC pick who plays which snake
//   words   : the words unlocked so far, one group (easy to expert) at a time
//   options : volumes, controls, display and developer options
//   keys    : the Controls page (key bindings)
menu_page = "main";
menu_sel = { main: 0, duo: menu_off("LOCAL") ? 1 : 0, options: 0, online: 0, touch: 0 };   // the highlighted item on each menu
keys_set = 0;           // Controls page: which key set (key_sets())
keys_row = 0;           // 0: the set's tabs, then one row per action, then Reset and Back
keys_col = 0;           // the key slot (0 to KEY_SLOTS - 1)
keys_wait = false;      // true: waiting for the key to put in the chosen slot
keys_note = "";         // a short message on the Controls page
keys_note_t = 0;

/// Goes to title menu _page with a click.
menu_go = function(_page)
{
    play_sfx(sfx.select);
    menu_page = _page;
    state = "title";
};

/// The Options menu's rows, in order (headers are drawn above the first row of each section).
options_rows = function()
{
    var _rows = [
        { name: "music",      header: "SOUND" },
        { name: "sfx",        header: "" },
        { name: "controls",   header: "CONTROLS" },
        { name: "touch",      header: "" },
        { name: "fullscreen", header: "DISPLAY" },
        { name: "dev_level",  header: "DEVELOPER" },
        { name: "dev_lives",  header: "" },
        { name: "no_damage",  header: "" },
        { name: "show_fps",   header: "" },
        { name: "show_boxes", header: "" },
        { name: "notes",      header: "" },
        { name: "back",       header: "" },
    ];
    // (No full screen and no notes folder in the browser version.)
    if (web_build()) _rows = array_filter(_rows, function(_r) { return _r.name != "fullscreen" && _r.name != "notes"; });
    // (Nor any notes on phones and tablets: they have the touch controls instead.)
    if (touch_on()) _rows = array_filter(_rows, function(_r) { return _r.name != "notes"; });
    else _rows = array_filter(_rows, function(_r) { return _r.name != "touch"; });
    menu_sel.options = min(menu_sel.options, array_length(_rows) - 1);
    return _rows;
};
/// The rows of Options > Touch controls.
touch_rows = ["size", "see", "left", "move", "reset", "back"];
egg_next   = 0;         // the face the next egg gets (see obj_egg); load_level sets it
level_index = 0;
words_got  = words_load();     // the words unlocked so far (saved): a struct with a true for each
words_peer = {};        // online, on the host: the words the joiner has unlocked
words_page = 0;         // the WORDS page: which group of words shows
last_word  = "";
popups     = [];        // world-space floating scores { x, y, text, life }
frame      = 0;
level_time = 0;

// ---------- Players ----------
// One or two snakes. Everything that belongs to one snake (score, lives, hearts, misses,
// checkpoint, camera, messages) lives in its struct in pl; the word is shared.
players_n = 1;          // chosen on the title screen
pl = [];                // built by new_game

make_player = function(_pid, _snake)
{
    return
    {
        pid: _pid,
        skin: snakes[_snake],
        score_now: 0,
        lives_left: (net_mode == "") ? settings.dev_lives : 3,
        hearts: 5,
        gems: 0,
        misses: 0,
        miss_letters: "",
        found_n: 0,         // letters of the word this snake found this level (each counts for its bonus)
        wrong_n: 0,         // wrong letters this snake picked this level (each costs its bonus)
        checkpoint_x: 0,
        checkpoint_y: 0,
        out: false,         // out of lives: watches the other snake until the next level
        inst: noone,        // its obj_player
        cam_x: 0,
        cam_y: 0,
        messages: [],       // { text, life }
        bonus: 0,           // level-clear tally
        shown: 0,
    };
};

// ---------- Level state ----------
boss = noone;
buddy_focus = noone;    // one player: the partner while it's thrown (the camera follows it; see scr_buddy)
lvl = undefined;
grid = [];
lvl_w = 1;
lava_pools = false;     // true in the lava levels: lava (T_SPIKES) is sunk level with the ground, and walked on
lvl_h = 1;
word = "";
guessed = "";           // shared: every letter either snake has picked up
start_x = 0;
start_y = 0;
tilemap = -1;
layers_made = [];
room_things = [];       // every instance the level room placed (clear_level removes them)
cam_x = 0;              // the single view's camera (title screen, game over...)
cam_y = 0;
cam_snap = false;       // true: cameras jump straight to their snakes (a new level)
shake_t = 0;            // frames of camera shake left (the mole's earthquake)
lights = [];            // dark levels: { x, y, r (size), torch } for the torches and crystals
shift_t = 0;            // the swamps: how far along the level the view being drawn is (0 to 1)
deco_layer = -1;        // the level's decoration layer (a frog's bush stays there when it's beaten)
mud = [];               // the swamps: a grid of muddy cells
water = [[false]];      // water[tx][ty]: true where the level has water (load_level fills it)
rock = [];              // rock[tx][ty]: true where solid ground is drawn as rock (empty: no rock)
currents = [];          // the level's currents: { x1, y1, x2, y2 (pixels), vx, vy }
title_pan = 0;

/// Shakes every camera for _frames frames; online the host passes it on.
shake = function(_frames)
{
    shake_t = max(shake_t, _frames);
    if (net_mode == "host") net_event({ t: "shake", f: _frames });
};

// ---------- Views: one full-window view, or two halves (top / bottom) ----------
split_on = false;
split_cam = camera_create_view(0, 0, SPLIT_VIEW_W, SPLIT_VIEW_H);

/// Switches between one view (640 x 360 in the whole window) and two views, one per snake.
set_split = function(_on)
{
    if (_on == split_on) return;
    split_on = _on;
    if (_on)
    {
        camera_set_view_size(view_camera[0], SPLIT_VIEW_W, SPLIT_VIEW_H);
        view_camera[1] = split_cam;
        view_visible[1] = true;
        view_xport[0] = 0; view_yport[0] = 0;   view_wport[0] = 1280; view_hport[0] = 360;
        view_xport[1] = 0; view_yport[1] = 360; view_wport[1] = 1280; view_hport[1] = 360;
    }
    else
    {
        camera_set_view_size(view_camera[0], 640, 360);
        view_visible[1] = false;
        view_xport[0] = 0; view_yport[0] = 0; view_wport[0] = 1280; view_hport[0] = 720;
    }
};

/// Moves the parallax background layers for a camera at (_cx, _cy). Called for each view.
place_parallax = function(_cx, _cy)
{
    if (!variable_instance_exists(id, "bg_layers")) return;
    // A level whose colours shift along it (the swamps: blue-green to purple): how far along
    // this view is; the scenery is tinted to match.
    shift_t = 0;
    if (!is_undefined(lvl.shift)) shift_t = clamp((_cx + 320) / (lvl_w * TILE), 0, 1);
    // Each layer sits where the room has it when the camera is at the bottom-left of the level,
    // and moves from there at its own speed (level_parallax). In a tall level (the climb up the
    // volcano) the scenery stays in view, sinking a little as the snakes climb.
    var _dy = _cy - (lvl_h * TILE - 360);
    for (var _k = 0; _k < array_length(bg_layers); _k++)
    {
        var _b = bg_layers[_k], _s = _b.scroll;
        layer_x(_b.lay, _b.xoff + _cx * _s[0] + frame * _b.hspeed);
        var _y = lvl.vertical ? _b.yoff + _dy + min(max(0, -_dy) * _s[2], _s[3]) : _b.yoff + _dy * _s[1];
        layer_y(_b.lay, _y + frame * _b.vspeed);
        if (!is_undefined(lvl.shift)) layer_background_blend(_b.el, merge_colour(_b.colour, lvl.shift.tint, shift_t));
    }
};

// ---------- Playable snakes (chosen on the title screen with Left / Right) ----------
// Peto (green) glides with a spinning tail; Sockee (red) can jump a second time in the air.
// name: in capitals for the HUD font; nice: for sentences; kind: what it is.
snakes =
[
    { name: "PETO", nice: "Peto", kind: "the green snake", power:"Jump again in the air to glide.  C: rocket boost upward", double_jump: false, boost: "up",
      head: spr_snake_head, body: spr_snake_body, tail: spr_snake_tail, ball: spr_snake_ball,
      colour: make_colour_rgb(120, 230, 90) },
    { name: "SOCKEE", nice: "Sockee", kind: "the red snake", power:"Press jump again in the air to double jump.  C: dash boost ahead", double_jump: true, boost: "dash",
      head: sprite_swap_red_green(spr_snake_head), body: sprite_swap_red_green(spr_snake_body),
      tail: sprite_swap_red_green(spr_snake_tail), ball: sprite_swap_red_green(spr_snake_ball),
      colour: make_colour_rgb(255, 110, 90) },
];
character = 0;         // player 1's snake; with two players, player 2 gets the other one

/// Shows a message in the middle of a snake's screen; without _p, on every snake's screen.
say = function(_text, _frames = 150, _p = undefined)
{
    for (var _k = 0; _k < array_length(pl); _k++)
    {
        if (is_undefined(_p) || pl[_k] == _p) array_push(pl[_k].messages, { text: _text, life: _frames });
    }
    // Online, the joiner's messages travel to its screen.
    if (net_mode == "host" && (is_undefined(_p) || _p.pid == 1)) net_event({ t: "say", m: _text, f: _frames });
};

/// A message for this PC's own screen(s) only: for things every PC sees happen by itself
/// (online, a plain say() on the host would show it twice on the joiner's screen).
say_here = function(_text, _frames = 150)
{
    say(_text, _frames, (net_mode == "") ? undefined : pl[my_pid]);
};

clear_messages = function()
{
    for (var _k = 0; _k < array_length(pl); _k++) pl[_k].messages = [];
};

add_popup = function(_x, _y, _text)
{
    array_push(popups, { x: _x, y: _y, text: _text, life: 50 });
};

/// Adds _n points to snake _p (a struct from pl), with a floating score at (_x, _y).
add_score = function(_n, _x = undefined, _y = undefined, _p = undefined)
{
    if (!is_undefined(_p)) _p.score_now += _n;
    if (!is_undefined(_x)) add_popup(_x, _y, string(_n));
};

/// The first snake still playing, or undefined.
any_player_in = function()
{
    for (var _k = 0; _k < array_length(pl); _k++) if (!pl[_k].out) return pl[_k];
    return undefined;
};

/// Removes everything a level created: instances, layers, tilemap, particles.
clear_level = function()
{
    // Everything the level room placed (whatever its object), then what the level made since.
    for (var _i = 0; _i < array_length(room_things); _i++) if (instance_exists(room_things[_i])) instance_destroy(room_things[_i]);
    room_things = [];
    with (obj_player) instance_destroy();
    with (obj_enemy) instance_destroy();
    with (obj_hazard) instance_destroy();
    with (obj_pickup) instance_destroy();
    boss = noone;
    with (obj_spring) instance_destroy();
    with (obj_umbrella) instance_destroy();
    with (obj_door) instance_destroy();
    with (obj_flag) instance_destroy();
    with (obj_sky) instance_destroy();
    with (obj_rockfall) instance_destroy();
    with (obj_hide_rock) instance_destroy();
    with (obj_nest) instance_destroy();
    with (obj_boulder_drop) instance_destroy();
    with (obj_darkness) instance_destroy();
    with (obj_water) instance_destroy();
    with (obj_box_egg) instance_destroy();
    with (obj_buddy) instance_destroy();
    with (obj_crate) instance_destroy();
    with (obj_combo_spot) instance_destroy();
    with (obj_speedblocks) instance_destroy();
    with (obj_gate) instance_destroy();
    with (obj_switch) instance_destroy();
    with (obj_ship) instance_destroy();
    with (obj_firepipe) instance_destroy();
    with (obj_dripper) instance_destroy();
    with (obj_ivy) instance_destroy();
    with (obj_fireflies) instance_destroy();
    buddy_focus = noone;
    lights = [];
    for (var _i = 0; _i < array_length(room_parts); _i++) if (part_system_exists(room_parts[_i])) part_system_destroy(room_parts[_i]);
    room_parts = [];
    for (var _i = 0; _i < array_length(layers_made); _i++) layer_destroy(layers_made[_i]);
    layers_made = [];
    part_particles_clear(ps);
    popups = [];
};

/// The tile to show for each grid cell: grass on top of ground, rounded ends, dirt below.
auto_tile = function(_tx, _ty)
{
    var _t = grid[_tx][_ty];
    switch (_t)
    {
        case T_ONEWAY: return 7;
        case T_CRACK:  return 8;
        case T_SPIKES: return 9;
        case T_SPEED:  return 0;    // speed blocks are drawn by obj_speedblocks
        case T_PIPE:   return 0;    // fire pipes are drawn by obj_firepipe
        case T_SOLID:
            var _base = 0;
            // The top row counts as covered, so a cave ceiling has no grass on top of it.
            // A lava pool is part of the ground: no grass under it, no rounded ends beside it.
            var _up = grid_type(_tx, _ty - 1), _lt = grid_type(_tx - 1, _ty), _rt = grid_type(_tx + 1, _ty);
            var _open_above = _ty > 0 && !is_blocking(_up) && !(lava_pools && _up == T_SPIKES);
            if (_open_above)
            {
                var _l = (!is_blocking(_lt) && !(lava_pools && _lt == T_SPIKES)) || _tx == 0;
                var _r = (!is_blocking(_rt) && !(lava_pools && _rt == T_SPIKES)) || _tx == lvl_w - 1;
                if (_tx == 0) _l = false;
                if (_tx == lvl_w - 1) _r = false;
                if (_l && _r) _base = 10;
                else if (_l) _base = 4;
                else if (_r) _base = 5;
                else _base = 1;
            }
            else if (_ty < lvl_h - 1 && !is_blocking(grid_type(_tx, _ty + 1))) _base = 6;
            else _base = ((_tx * 7 + _ty * 3) mod 2 == 0) ? 2 : 3;
            // Rock (beach levels): the same shapes from the rock tiles after the first 11.
            if (array_length(rock) > 0 && rock[_tx][_ty]) return (_base == 10) ? 17 : _base + 10;
            return _base;
    }
    return 0;
};

/// Builds level _i: grid, tilemap, decorations, parallax layers and every creature and item.
/// With _with_player false (title screen) the level is only scenery.
load_level = function(_i, _with_player)
{
    clear_level();
    egg_next = _i;          // eggs take the three faces in turn, from a different one each level
    // The level is a room (see scr_levels): its settings, collision, areas, art and things.
    lvl = level_read(levels[_i]);
    if (is_undefined(lvl.music)) lvl.music = area_music(_i);
    // In the volcano and canyon levels the spike tile is a pool of lava set into the ground.
    lava_pools = lvl.deco == "volcano";
    grid = lvl.grid;
    lvl_w = lvl.w;
    lvl_h = lvl.h;

    // Sky (an object drawing a gradient, or the Sky layer's picture). The scenery in front of
    // it (the room's background layers) comes after the art, below.
    var _sky_layer = layer_create(1000, "Sky");
    array_push(layers_made, _sky_layer);
    instance_create_layer(0, 0, _sky_layer, obj_sky);
    // The sky draws first in every view: place the parallax layers for that view's camera.
    layer_script_begin(_sky_layer, parallax_for_view);

    // Rock (a grid of cells drawn with the rock tiles).
    rock = [];
    if (array_length(lvl.rocks) > 0)
    {
        rock = array_create(lvl_w);
        for (var _x = 0; _x < lvl_w; _x++) rock[_x] = array_create(lvl_h, false);
        for (var _k = 0; _k < array_length(lvl.rocks); _k++)
        {
            var _rr = lvl.rocks[_k];
            for (var _x = max(0, _rr[0]); _x <= min(lvl_w - 1, _rr[2]); _x++)
                for (var _y = max(0, _rr[1]); _y <= min(lvl_h - 1, _rr[3]); _y++) rock[_x][_y] = true;
        }
    }

    // Water (a grid of wet cells) and currents, drawn by obj_water over the creatures.
    water = array_create(lvl_w);
    for (var _x = 0; _x < lvl_w; _x++) water[_x] = array_create(lvl_h, false);
    for (var _k = 0; _k < array_length(lvl.water); _k++)
    {
        var _wr = lvl.water[_k];
        for (var _x = max(0, _wr[0]); _x <= min(lvl_w - 1, _wr[2]); _x++)
            for (var _y = max(0, _wr[1]); _y <= min(lvl_h - 1, _wr[3]); _y++) water[_x][_y] = true;
    }
    currents = lvl.currents;
    if (array_length(lvl.water) > 0 || array_length(currents) > 0)
    {
        var _water_layer = layer_create(-60, "Water");
        array_push(layers_made, _water_layer);
        instance_create_layer(0, 0, _water_layer, obj_water);
    }

    // Mud (the swamps): a grid of muddy cells, drawn by obj_mud over the snakes in it.
    mud = array_create(lvl_w);
    for (var _x = 0; _x < lvl_w; _x++) mud[_x] = array_create(lvl_h, false);
    for (var _k = 0; _k < array_length(lvl.mud); _k++)
    {
        var _mr = lvl.mud[_k];
        for (var _x = max(0, _mr[0]); _x <= min(lvl_w - 1, _mr[2]); _x++)
            for (var _y = max(0, _mr[1]); _y <= min(lvl_h - 1, _mr[3]); _y++) mud[_x][_y] = true;
    }
    if (array_length(lvl.mud) > 0)
    {
        var _mud_layer = layer_create(-60, "Mud");
        array_push(layers_made, _mud_layer);
        instance_create_layer(0, 0, _mud_layer, obj_mud);
    }

    // A dark level: a shadow over the view, with light around torches, crystals and snakes.
    if (lvl.dark > 0)
    {
        var _dark_layer = layer_create(-900, "Dark");
        array_push(layers_made, _dark_layer);
        instance_create_layer(0, 0, _dark_layer, obj_darkness);
    }

    // The room's layers keep their order: a layer above Instances is drawn in front of the
    // creatures (but under the water and the dark), one below it behind them (but in front of the sky).
    var _depth_of = function(_d) { return clamp(_d - lvl.inst_depth, -50, 700); };

    // The art: the room's tile layers as painted ("Tiles" is the one cracked blocks break out
    // of). A room with no art tiles at all is drawn from its Collision with its tileset.
    tilemap = -1;
    var _tiles_depth = 100;
    lvl.auto_tiles = !lvl.has_art;
    if (lvl.auto_tiles)
    {
        var _tile_layer = layer_create(100, "Tiles");
        array_push(layers_made, _tile_layer);
        tilemap = layer_tilemap_create(_tile_layer, 0, 0, lvl.tileset, lvl_w, lvl_h);
        for (var _x = 0; _x < lvl_w; _x++) for (var _y = 0; _y < lvl_h; _y++) tilemap_set(tilemap, auto_tile(_x, _y), _x, _y);
    }
    else for (var _k = 0; _k < array_length(lvl.art); _k++)
    {
        var _a = lvl.art[_k];
        var _art_layer = layer_create(_depth_of(_a.depth), _a.name);
        array_push(layers_made, _art_layer);
        layer_set_visible(_art_layer, _a.visible);
        var _tm = layer_tilemap_create(_art_layer, _a.x, _a.y, _a.tileset, _a.w, _a.h);
        for (var _c = 0; _c < array_length(_a.tiles); _c++) if (_a.tiles[_c] != 0) tilemap_set(_tm, _a.tiles[_c], _c mod _a.w, _c div _a.w);
        if (tilemap == -1 || _a.name == "Tiles") { tilemap = _tm; _tiles_depth = layer_get_depth(_art_layer); }
    }

    // The room's sprites (asset layers), as placed. Torches, lanterns, anemones and crystals
    // give off light in a dark level.
    deco_layer = -1;
    for (var _k = 0; _k < array_length(lvl.sprite_layers); _k++)
    {
        var _sl = lvl.sprite_layers[_k];
        var _lay = layer_create(_depth_of(_sl.depth), _sl.name);
        array_push(layers_made, _lay);
        layer_set_visible(_lay, _sl.visible);
        if (_sl.name == "Deco" || (deco_layer == -1 && array_length(_sl.sprites) > 0)) deco_layer = _lay;
        for (var _j = 0; _j < array_length(_sl.sprites); _j++)
        {
            var _e = _sl.sprites[_j];
            var _sp = layer_sprite_create(_lay, _e.x, _e.y, _e.sprite_index);
            layer_sprite_xscale(_sp, _e.image_xscale);
            layer_sprite_yscale(_sp, _e.image_yscale);
            layer_sprite_angle(_sp, _e.image_angle);
            layer_sprite_blend(_sp, _e.image_blend);
            layer_sprite_alpha(_sp, _e.image_alpha);
            layer_sprite_index(_sp, _e.image_index);
            layer_sprite_speed(_sp, _e.image_speed);
            if (_e.sprite_index == spr_torch) array_push(lights, { x: _e.x, y: _e.y - 12, r: 2.3, torch: true });
            else if (_e.sprite_index == spr_lantern) array_push(lights, { x: _e.x, y: _e.y + 22, r: 2.2, torch: true });
            else if (_e.sprite_index == spr_anemone) array_push(lights, { x: _e.x, y: _e.y - 18, r: 1.6, torch: false });
            else if (_e.sprite_index == spr_crystal || _e.sprite_index == spr_crystal_violet) array_push(lights, { x: _e.x, y: _e.y - 10, r: 0.7, torch: false });
        }
        // Its Particle Systems, as placed.
        for (var _j = 0; _j < array_length(_sl.particles); _j++)
        {
            var _e = _sl.particles[_j];
            var _ps = part_system_create_layer(_lay, false, _e.ps);
            array_push(room_parts, _ps);
            // (Its scale can only be set on its layer element.)
            var _els = layer_get_all_elements(_lay);
            for (var _n = 0; _n < array_length(_els); _n++)
            {
                var _el = _els[_n];
                if (layer_get_element_type(_el) != layerelementtype_particlesystem || layer_particle_get_instance(_el) != _ps) continue;
                layer_particle_x(_el, _e.x);
                layer_particle_y(_el, _e.y);
                layer_particle_xscale(_el, _e.xscale);
                layer_particle_yscale(_el, _e.yscale);
                layer_particle_angle(_el, _e.angle);
                layer_particle_blend(_el, _e.blend);
                layer_particle_alpha(_el, _e.alpha);
            }
        }
    }
    if (deco_layer == -1)
    {
        deco_layer = layer_create(_tiles_depth - 5, "Deco");
        array_push(layers_made, deco_layer);
    }

    // The scenery: the room's background layers with a picture, scrolled by place_parallax.
    // Those behind the art keep their order between the art and the sky (depth 800 to 990);
    // one placed in front of the art stays in front.
    array_sort(lvl.backs, function(_a, _b) { return _a.depth - _b.depth; });
    bg_layers = [];
    var _behind = 0;
    for (var _k = 0; _k < array_length(lvl.backs); _k++)
    {
        var _b = lvl.backs[_k];
        var _bd = _depth_of(_b.depth);
        if (_bd > _tiles_depth) { _bd = min(800 + _behind * 30, 990); _behind++; }
        var _blay = layer_create(_bd, _b.name);
        array_push(layers_made, _blay);
        layer_set_visible(_blay, _b.visible);
        var _bgel = layer_background_create(_blay, _b.sprite);
        layer_background_htiled(_bgel, _b.htiled);
        layer_background_vtiled(_bgel, _b.vtiled);
        layer_background_stretch(_bgel, _b.stretch);
        layer_background_xscale(_bgel, _b.xscale);
        layer_background_yscale(_bgel, _b.yscale);
        layer_background_blend(_bgel, _b.colour);
        layer_background_alpha(_bgel, _b.alpha);
        array_push(bg_layers, { lay: _blay, el: _bgel, colour: _b.colour, scroll: _b.scroll,
                                xoff: _b.xoff, yoff: _b.yoff, hspeed: _b.hspeed, vspeed: _b.vspeed });
    }

    // Plants on the grass and vines under the ledges, as sprites on an asset layer.
    // In the cavern: glowing crystals and mushrooms on the floor, stalactites under the rock.
    // (The dark hollow has no mushrooms; its crystals give off a little light.)
    // The bone pit ("bone"): violet crystals and piles of bones, purple-tinted stalactites.
    // The sunken grotto ("sea"): sea-blue crystals, shells and seaweed, blue-grey stalactites.
    // Inside the shipwreck ("ship"): barrels and piles of gold on the decks, ropes hanging down.
    // The beach ("beach"): starfish, shells and sandcastles.
    var _bonez = lvl.deco == "bone";
    var _sea = lvl.deco == "sea";
    var _ship = lvl.deco == "ship";
    var _beach = lvl.deco == "beach";
    var _swamp = lvl.deco == "swamp";      // the swamps: blue night flowers; no plain bushes (frogs hide in bushes)
    var _volc = lvl.deco == "volcano";     // the volcano: glowing orange crystals, rock spikes under the ledges
    var _cave = lvl.deco == "cave" || _bonez || _sea || _volc;
    // (Only with auto_deco in the room's settings: rooms have their decoration placed by hand.)
    var _deco = deco_layer;
    random_set_seed(1000 + _i);
    for (var _x = 1; _x < lvl_w - 1 && lvl.auto_deco; _x++)
    {
        for (var _y = 1; _y < lvl_h; _y++)
        {
            var _here = grid[_x][_y];
            if (_here == T_SOLID && grid[_x][_y - 1] == T_EMPTY && _ship)
            {
                // (Not under water: nothing floats about on the flooded floors.)
                var _sr = irandom(9);
                if (!water[_x][_y - 1])
                {
                    if (_sr == 0) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 2, spr_barrel);
                    else if (_sr == 1) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 2, spr_coins);
                }
            }
            else if (_here == T_SOLID && grid[_x][_y - 1] == T_EMPTY && _beach)
            {
                // The beach: starfish, shells and the odd sandcastle on the sand.
                var _br = irandom(11);
                if (_br == 0) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 3, spr_starfish);
                else if (_br == 1) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, spr_shell);
                else if (_br == 2 && !(array_length(rock) > 0 && rock[_x][_y]) && grid[_x + 1][_y] == T_SOLID && grid[_x + 1][_y - 1] == T_EMPTY) layer_sprite_create(_deco, _x * TILE + 32, _y * TILE + 3, spr_sandcastle);
            }
            else if (_here == T_SOLID && grid[_x][_y - 1] == T_EMPTY && !mud[_x][_y - 1])
            {
                var _roll = irandom(9);
                if (_roll == 0)
                {
                    var _cr = layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, _bonez ? spr_crystal_violet : (_cave ? spr_crystal : spr_flower));
                    if (_sea) layer_sprite_blend(_cr, make_colour_rgb(120, 230, 255));
                    if (_volc) layer_sprite_blend(_cr, make_colour_rgb(255, 150, 60));
                    if (_swamp) layer_sprite_blend(_cr, make_colour_rgb(140, 170, 255));
                    if (_cave) array_push(lights, { x: _x * TILE + 16, y: _y * TILE - 6, r: 0.7, torch: false });
                }
                else if (_roll == 1 && _bonez) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, spr_bones);
                else if (_roll == 1 && _sea) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, spr_shell);
                else if ((_roll == 2 || _roll == 3) && _sea) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, spr_weed);
                else if (_roll == 4 && _sea && lvl.swim == "free") layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, spr_coral);
                else if (_roll == 1 && lvl.mushrooms) layer_sprite_create(_deco, _x * TILE + 16, _y * TILE + 4, spr_mushroom);
                else if (_roll == 2 && !_cave && !_swamp && grid[_x + 1][_y] == T_SOLID && grid[_x + 1][_y - 1] == T_EMPTY) layer_sprite_create(_deco, _x * TILE + 32, _y * TILE + 6, spr_bush);
            }
            if (_here == T_SOLID && _y < lvl_h - 1 && grid[_x][_y + 1] == T_EMPTY && irandom(lvl.vine_odds) == 0)
            {
                var _hang = layer_sprite_create(_deco, _x * TILE + 16, (_y + 1) * TILE - 4, _ship ? spr_rope : (_cave ? spr_stalactite : spr_vine));
                if (_bonez) layer_sprite_blend(_hang, make_colour_rgb(190, 140, 200));
                if (_sea) layer_sprite_blend(_hang, make_colour_rgb(140, 190, 210));
                if (_volc) layer_sprite_blend(_hang, make_colour_rgb(150, 110, 100));
                if (_swamp) layer_sprite_blend(_hang, make_colour_rgb(120, 170, 160));
            }
        }
    }
    randomise();

    // A new word, and every spawn from the level plan.
    word = next_word(_i);
    last_word = word;
    guessed = "";
    level_time = 0;

    // Everything placed in the room, where it was placed, with the settings from its Creation
    // Code (set before its Create event, like any instance made with a struct).
    start_x = lvl.start[0];
    start_y = lvl.start[1];
    var _letter_spots = [];
    var _layer_for = {};        // the room's other instance layers, made the first time they're needed
    var _monkey = false;
    for (var _k = 0; _k < array_length(lvl.things); _k++)
    {
        var _t = lvl.things[_k];
        // The super egg only exists when two snakes play (split screen or online).
        if (_t.obj == obj_super_egg && !(_with_player && array_length(pl) == 2)) continue;
        var _lay = "Instances";
        if (_t.layer != "Instances")
        {
            if (!variable_struct_exists(_layer_for, _t.layer))
            {
                var _nl = layer_create(_depth_of(_t.depth), _t.layer);
                array_push(layers_made, _nl);
                _layer_for[$ _t.layer] = _nl;
            }
            _lay = _layer_for[$ _t.layer];
        }
        var _v = _t.vars;
        if (_t.xs != 1) _v.image_xscale = _t.xs;
        if (_t.ys != 1) _v.image_yscale = _t.ys;
        if (_t.angle != 0) _v.image_angle = _t.angle;
        if (_t.colour != c_white) _v.image_blend = _t.colour;
        if (_t.alpha < 1) _v.image_alpha = _t.alpha;
        if (_t.index != 0) _v.image_index = _t.index;
        var _inst = instance_create_layer(_t.x, _t.y, _lay, _t.obj, _v);
        array_push(room_things, _inst);
        // Online, both PCs build the same room, so the order of the things names each one.
        _inst.net_id = _k;
        if (_t.obj == obj_letter) array_push(_letter_spots, _inst);
        if (_t.obj == obj_monkey) _monkey = true;
        if (object_is_ancestor(_t.obj, obj_boss))
        {
            boss = _inst;
            // How far it may roam: the room's obj_mark_arena (else its own default).
            if (!is_undefined(lvl.arena)) { boss.arena_x1 = lvl.arena[0]; boss.arena_x2 = lvl.arena[1]; }
            // The bombard is up on its ship's deck: obj_mark_shore says where the shore is.
            if (_t.obj == obj_boss_bombard && !is_undefined(lvl.shore)) { boss.shore_x = lvl.shore[0]; boss.shore_y = lvl.shore[1]; }
        }
    }
    // Mango's rocks: already on every perch and at his hiding place (scenery only).
    if (_monkey)
    {
        for (var _r = 0; _r < array_length(lvl.perches); _r++) instance_create_layer(lvl.perches[_r][0], lvl.perches[_r][1] + 2, "Instances", obj_hide_rock);
        instance_create_layer(lvl.monkey_hide[0], lvl.monkey_hide[1] + 2, "Instances", obj_hide_rock);
    }

    // Speed blocks (only SNUG-ATTACK breaks them) are drawn by their own object.
    var _speed = false;
    for (var _x = 0; _x < lvl_w && !_speed; _x++) for (var _y = 0; _y < lvl_h; _y++) if (grid[_x][_y] == T_SPEED) { _speed = true; break; }
    if (_speed)
    {
        var _sl = layer_create(_tiles_depth - 1, "Speed");
        array_push(layers_made, _sl);
        instance_create_layer(0, 0, _sl, obj_speedblocks);
    }

    // Layer effects from the room (Hue, Colourise...), on the layers made from it. An Effect
    // layer, or one with nothing made on it, gets a layer of its own just in front of the
    // next layer behind it that was made; in front of all of them, it is in front of the water,
    // mud and darkness too. (Instances is room1's own layer: its effect is cleared each level.)
    layer_clear_fx(layer_get_id("Instances"));
    for (var _k = 0; _k < array_length(lvl.effects); _k++)
    {
        var _e = lvl.effects[_k];
        if (_e.name == "Markers" || _e.name == "Collision") continue;
        var _lay = layer_get_id(_e.name);
        if (_lay == -1)
        {
            var _d = 1001, _front = true;
            for (var _j = 0; _j < array_length(lvl.layer_order); _j++)
            {
                var _o = lvl.layer_order[_j];
                if (_o.name == "Markers" || _o.name == "Collision" || _o.name == _e.name) continue;
                var _made = layer_get_id(_o.name);
                if (_made == -1) continue;
                if (_o.depth < _e.depth) { _front = false; continue; }
                _d = _front ? -1000 : layer_get_depth(_made) - 1;
                break;
            }
            _lay = layer_create(_d, _e.name);
            array_push(layers_made, _lay);
        }
        var _fx = fx_create(_e.fx);
        fx_set_parameters(_fx, _e.params);
        // An Effect layer colours everything behind it; a layer's own Effect, only that layer.
        fx_set_single_layer(_fx, _e.single);
        layer_set_fx(_lay, _fx);
    }

    // Letters: every letter of the word once, the other spots get different wrong letters.
    // With a long word, hardly ever 3 wrong ones in a row on the way through the level.
    // A boss keeps one letter of the word for itself; beating it is the only way to get it.
    var _need = word_hidden_letters(word, "");
    if (instance_exists(boss) && array_length(_need) > 1)
    {
        var _b = irandom(array_length(_need) - 1);
        boss.ch = _need[_b];
        array_delete(_need, _b, 1);
    }
    // The spots in the order the snakes come to them: left to right, or from the bottom up.
    // (Online, the joiner gets the host's letters: see the "level" event.)
    if (net_mode != "client")
    {
        // A short word leaves some spots empty (see word_max_wrong).
        while (array_length(_letter_spots) - array_length(_need) > word_max_wrong(word))
        {
            var _j = irandom(array_length(_letter_spots) - 1);
            instance_destroy(_letter_spots[_j]);
            array_delete(_letter_spots, _j, 1);
        }
        if (lvl.vertical) array_sort(_letter_spots, function(_a, _b) { return sign(_b.y - _a.y); });
        else array_sort(_letter_spots, function(_a, _b) { return sign(_a.x - _b.x); });
        _need = array_shuffle(_need);
        var _pool = [];
        for (var _c = 0; _c < 26; _c++)
        {
            var _ch = chr(ord("A") + _c);
            if (!word_has_letter(word, _ch)) array_push(_pool, _ch);
        }
        _pool = array_shuffle(_pool);
        var _right = array_length(_need);
        var _plan = word_layout(_right, array_length(_letter_spots) - _right, irandom(WRONG_ROW_ODDS - 1) == 0);
        if (!word_is_long(word)) _plan = array_shuffle(_plan);
        for (var _k = 0; _k < array_length(_letter_spots); _k++) _letter_spots[_k].ch = array_pop(_plan[_k] ? _need : _pool);
    }

    if (_with_player)
    {
        // Each snake starts a level with full hearts and no misses; player 2 a step behind.
        for (var _k = 0; _k < array_length(pl); _k++)
        {
            var _p = pl[_k];
            _p.hearts = 5;
            _p.misses = 0;
            _p.miss_letters = "";
            _p.found_n = 0;
            _p.wrong_n = 0;
            _p.checkpoint_x = start_x - _k * 26;
            _p.checkpoint_y = start_y;
            // Online, the other PC's snake is a "remote" copy that only shows where it is.
            _p.inst = _p.out ? noone : instance_create_layer(_p.checkpoint_x, start_y, "Instances", obj_player, { pid: _k, remote: (net_mode != "" && _k != my_pid) });
        }
    }
    cam_x = max(0, start_x - 200);
    cam_y = max(0, lvl_h * TILE - 360);
    cam_snap = true;
    play_music(_with_player ? lvl.music : "mus_menu.ogg");
};

/// The secret word for level _level: harder as the levels go on, and never one that is already
/// unlocked (online, by either player) while there are others left.
next_word = function(_level)
{
    var _tier = word_tier_for_level(_level, array_length(levels));
    var _used = {};
    var _mine = variable_struct_get_names(words_got), _theirs = variable_struct_get_names(words_peer);
    for (var _k = 0; _k < array_length(_mine); _k++) _used[$ _mine[_k]] = true;
    for (var _k = 0; _k < array_length(_theirs); _k++) _used[$ _theirs[_k]] = true;
    var _word = word_pick(_tier, _used, last_word);
    if (_word == "") _word = word_pick(_tier, words_got, last_word);
    if (_word == "") _word = word_pick(_tier, {}, last_word);     // every word is unlocked: start over
    return _word;
};

/// The word is found: it goes on the WORDS page and doesn't come back.
unlock_word = function()
{
    if (variable_struct_exists(words_got, word)) return;
    words_got[$ word] = true;
    words_save(word);
};

new_game = function(_first_level = 0)
{
    // Player 1 has the snake chosen on the title screen; player 2 the other one.
    pl = [];
    for (var _k = 0; _k < players_n; _k++) array_push(pl, make_player(_k, (_k == 0) ? character : 1 - character));
    level_index = _first_level;
    start_level();
};

/// Level skip: jumps straight to the next level (or the victory screen after the last).
skip_level = function()
{
    audio_resume_all();
    level_index++;
    if (level_index >= array_length(levels))
    {
        state = "victory";
        xmas_clear_music();
    }
    else start_level();
};

start_level = function()
{
    // A snake that ran out of lives comes back for the new level with one life.
    for (var _k = 0; _k < array_length(pl); _k++)
    {
        if (pl[_k].out) { pl[_k].out = false; pl[_k].lives_left = 1; }
    }
    load_level(level_index, true);
    state = "play";
    clear_messages();
    if (net_pause_me || net_pause_peer) audio_resume_all();
    net_pause_me = false;
    net_pause_peer = false;
    if (net_mode == "host")
    {
        // Tell the joiner first, so the messages below arrive after its level is built.
        net_level_serial++;
        net_send_level();
        net_sent_state = "play";
    }
    say(lvl.name, 180);
    say("FIND THE LETTERS. OPEN THE DOOR.", 180);
};

/// The hangman rule: a right letter opens part of the word for both snakes; a wrong one is a
/// miss for both (the snakes share one miss bar). When the bar is full, the snake _by (an
/// obj_player) that picked up the wrong letter loses a life. The bar doesn't empty when a
/// snake loses a life (only at the start of a level), so once it's full, every wrong letter
/// costs the snake that took it a life.
on_letter = function(_ch, _x, _y, _by)
{
    var _p = stats_of(_by);
    guessed += _ch;
    if (word_has_letter(word, _ch))
    {
        add_score(500 * word_count_letter(word, _ch), _x, _y - 20, _p);
        _p.found_n += word_count_letter(word, _ch);
        burst(_x, _y, make_colour_rgb(80, 255, 120), 18);
        play_sfx(sfx.right);
        if (instance_exists(_by)) with (_by) body_len = min(14, body_len + 1);
        if (word_is_solved(word, guessed))
        {
            unlock_word();
            if (net_mode == "host") words_peer[$ word] = true;
            with (obj_door) open = true;
            play_sfx(sfx.door);
            say("THE WORD IS " + word + "! THE DOOR IS OPEN!", 200);
        }
        else say("YES! " + _ch + " IS IN THE WORD", 100);
    }
    else
    {
        // One shared miss bar: the miss counts for every snake (but only costs the bonus of
        // the snake that picked it).
        _p.wrong_n++;
        var _was_full = _p.misses >= MAX_MISSES;
        for (var _k = 0; _k < array_length(pl); _k++)
        {
            pl[_k].misses = min(MAX_MISSES, pl[_k].misses + 1);
            if (string_length(pl[_k].miss_letters) < MAX_MISSES) pl[_k].miss_letters += _ch;
        }
        burst(_x, _y, make_colour_rgb(255, 60, 90), 18);
        play_sfx(sfx.wrong);
        if (_p.misses >= MAX_MISSES)
        {
            say(_was_full ? ("NO " + _ch + "! " + _p.skin.name + " LOSES A LIFE") : (string(MAX_MISSES) + " MISSES! " + _p.skin.name + " LOSES A LIFE"), 160);
            player_died(_by, false);
        }
        else say("NO " + _ch + " IN THIS WORD", 100);
        if (word_streak_full(word, guessed) && !word_is_solved(word, guessed)) say("WRONG LETTERS FADE UNTIL YOU FIND A RIGHT ONE", 160);
    }
};

/// Snake _inst loses a heart; at zero hearts, a life.
hurt_player = function(_inst)
{
    // Online, the joiner's own snake has been hurt: the host keeps the hearts.
    if (net_mode == "client") { play_sfx(sfx.hurt); net_event({ t: "hurt" }); return; }
    var _p = _inst.stats;
    play_sfx(sfx.hurt);
    if (settings.no_damage && net_mode == "") return;    // Developer option
    _p.hearts--;
    if (_p.hearts <= 0) player_died(_inst);
};

/// Snake _inst loses a life and goes back to its own checkpoint. Out of lives, it is out
/// until the next level; when no snake is left, the game is over. With two snakes, the other
/// one is told too (_tell_mate false: everyone was already told).
player_died = function(_inst, _tell_mate = true)
{
    if (!instance_exists(_inst)) return;
    if (net_mode == "client")
    {
        // The joiner's snake fell in a pit: hide it until the host says where to come back.
        if (!_inst.hidden)
        {
            _inst.hidden = true;
            _inst.vx = 0;
            _inst.vy = 0;
            play_sfx(sfx.die);
            net_event({ t: "died" });
        }
        return;
    }
    var _p = _inst.stats;
    play_sfx(sfx.die);
    _p.lives_left--;
    // The friend hears it too (online, on the joiner's PC).
    var _friend = (array_length(pl) == 2) ? pl[1 - _p.pid] : undefined;
    if (net_mode == "host" && _p.pid == 0) net_event({ t: "dsfx" });
    // (The shared miss bar stays as it is: it only empties at the start of a level.)
    if (_p.lives_left <= 0)
    {
        var _ex = _inst.safe_x;
        var _ey = _inst.safe_y;
        _p.out = true;
        _p.inst = noone;
        instance_destroy(_inst);
        var _mate = any_player_in();
        if (is_undefined(_mate))
        {
            if (net_mode == "host" && _p.pid == 1) net_event({ t: "out" });
            state = "gameover";
            stop_music();
            return;
        }
        // Two players: the snake comes back in a Snake Egg, parachuted to where it last stood safely,
        // and watches its friend, who can break the egg to bring it back with one life.
        make_box_egg(_p.pid, _ex, _ey);
        if (net_mode == "host") net_event({ t: "egg", p: _p.pid, x: _ex, y: _ey });
        say(_p.skin.name + " IS COMING BACK IN AN EGG!", 180, _mate);
        say("FIND THE EGG AND HIT IT TO HATCH " + _p.skin.name + "!", 200, _mate);
    }
    else
    {
        _p.hearts = 5;
        with (_inst)
        {
            x = _p.checkpoint_x;
            y = _p.checkpoint_y;
            vx = 0;
            vy = 0;
            invuln = 120;
            ball = false;
            boost_t = 0;
            reset_body();
        }
        if (net_mode == "host" && _p.pid == 1) net_event({ t: "respawn", x: _p.checkpoint_x, y: _p.checkpoint_y });
        say("OUCH! " + string(_p.lives_left) + ((_p.lives_left == 1) ? " LIFE LEFT" : " LIVES LEFT"), 120, _p);
        if (_tell_mate && !is_undefined(_friend) && !_friend.out)
            say(_p.skin.name + " LOST A LIFE! " + string(_p.lives_left) + ((_p.lives_left == 1) ? " LIFE LEFT" : " LIVES LEFT"), 150, _friend);
    }
    // A boss goes back to sleep (keeping its damage) until a snake returns.
    if (instance_exists(boss) && boss.active)
    {
        var _b = boss;
        var _near = false;
        with (obj_player) if (id != _inst && _b.snake_in_arena(id)) _near = true;
        if (!_near)
        {
            boss.active = false;
            with (obj_hazard) instance_destroy();
            play_music(lvl.music);
        }
    }
};

/// Makes the Snake Egg of the snake with pid _pid at (_x, _y) (one per snake).
make_box_egg = function(_pid, _x, _y)
{
    with (obj_box_egg) if (pid == _pid) instance_destroy();
    instance_create_layer(_x, _y, "Instances", obj_box_egg, { pid: _pid });
    burst(_x, _y - 8, pl[_pid].skin.colour, 16);
};

/// The egg of snake _pid was broken at (_x, _y): it comes back there with one life. The
/// host (or an offline game) decides; online it tells the joiner.
revive_player = function(_pid, _x, _y)
{
    if (_pid < 0 || _pid >= array_length(pl)) return;
    var _p = pl[_pid];
    // (A scorched egg: the snake comes out smoking, in a firefighter's helmet.)
    var _scorched = false;
    with (obj_box_egg) if (pid == _pid) { _scorched = scorched; instance_destroy(); }
    if (!_p.out || instance_exists(_p.inst)) return;
    _p.out = false;
    if (net_mode != "client")
    {
        _p.lives_left = 1;
        _p.hearts = 5;
    }
    _p.inst = instance_create_layer(_x, _y, "Instances", obj_player, { pid: _pid, remote: (net_mode != "" && _pid != my_pid) });
    with (_p.inst)
    {
        invuln = 120;
        vy = -6;
        net_tx = x;
        net_ty = y;
        if (_scorched) { firehat = true; smoke_t = 300; }
    }
    if (_scorched && net_mode != "client") say(_p.skin.name + " COMES OUT SMOKY... AND DRESSED FOR IT!", 180);
    play_sfx(sfx.oneup);
    burst(_x, _y - 8, _p.skin.colour, 24);
    if (net_mode == "host") net_event({ t: "revive", p: _pid, x: _x, y: _y });
    if (net_mode != "client")
    {
        say(_p.skin.name + " IS BACK!", 120);
        say("ONLY ONE LIFE: CAREFUL!", 120, _p);
    }
};

/// F1 (offline): every snake still in goes back to its own last checkpoint, without losing
/// a life. A boss goes back to sleep (keeping its damage) until a snake returns.
respawn_at_checkpoints = function()
{
    with (obj_hazard) instance_destroy();
    for (var _k = 0; _k < array_length(pl); _k++)
    {
        var _p = pl[_k];
        if (_p.out || !instance_exists(_p.inst)) continue;
        with (_p.inst)
        {
            x = _p.checkpoint_x;
            y = _p.checkpoint_y;
            vx = 0;
            vy = 0;
            invuln = 120;
            ball = false;
            boost_t = 0;
            reset_body();
        }
    }
    if (instance_exists(boss) && boss.active)
    {
        boss.active = false;
        play_music(lvl.music);
    }
    say("BACK TO THE CHECKPOINT", 90);
};

/// Breaks the cracked block at tile (_tx, _ty) and re-tiles its neighbours; 50 points to
/// snake _p. Online, the host passes it on so both PCs have the same blocks.
smash_tile = function(_tx, _ty, _p = undefined)
{
    if (_tx < 0 || _ty < 0 || _tx >= lvl_w || _ty >= lvl_h || (grid[_tx][_ty] != T_CRACK && grid[_tx][_ty] != T_SPEED)) return;
    // A speed block bursts in sparks as well as rubble.
    if (grid[_tx][_ty] == T_SPEED) burst(_tx * TILE + 16, _ty * TILE + 16, make_colour_rgb(255, 160, 40), 10);
    grid[_tx][_ty] = T_EMPTY;
    // Painted art: the block's own tile goes. Art drawn from Collision: its neighbours re-tile.
    if (!lvl.auto_tiles) tilemap_set(tilemap, 0, _tx, _ty);
    else for (var _ox = -1; _ox <= 1; _ox++)
    {
        for (var _oy = -1; _oy <= 1; _oy++)
        {
            var _nx = _tx + _ox;
            var _ny = _ty + _oy;
            if (_nx >= 0 && _ny >= 0 && _nx < lvl_w && _ny < lvl_h) tilemap_set(tilemap, auto_tile(_nx, _ny), _nx, _ny);
        }
    }
    part_particles_create(ps, _tx * TILE + 16, _ty * TILE + 16, pt_rock, 14);
    play_sfx(sfx.smash);
    add_score(50, _tx * TILE + 16, _ty * TILE, _p);
    if (net_mode == "host") net_event({ t: "smash", x: _tx, y: _ty });
};

/// A switch was pulled: the level's switch logs (lvl.switch_logs, [x1, x2, row] each), if it
/// has any, drop into place as one-way logs, a way up for the other snake.
drop_switch_logs = function()
{
    if (!variable_struct_exists(lvl, "switch_logs")) return;
    var _logs = lvl.switch_logs;
    for (var _i = 0; _i < array_length(_logs); _i++)
    {
        var _l = _logs[_i];
        for (var _tx = _l[0]; _tx <= _l[1]; _tx++)
        {
            if (grid[_tx][_l[2]] != T_EMPTY) continue;
            grid[_tx][_l[2]] = T_ONEWAY;
            burst(_tx * TILE + 16, _l[2] * TILE + 8, make_colour_rgb(200, 150, 90), 3);
        }
        // (Painted art: only the logs' own tiles, the level tileset's log; else the neighbours re-tile too.)
        var _m = lvl.auto_tiles ? 1 : 0;
        for (var _tx = _l[0] - _m; _tx <= _l[1] + _m; _tx++)
            for (var _ty = _l[2] - _m; _ty <= _l[2] + _m; _ty++)
                if (_tx >= 0 && _ty >= 0 && _tx < lvl_w && _ty < lvl_h && (_m == 1 || grid[_tx][_ty] == T_ONEWAY)) tilemap_set(tilemap, auto_tile(_tx, _ty), _tx, _ty);
    }
    shake(6);
    say("LOGS DROPPED DOWN: CLIMB UP TO THE LEDGE!", 200);
};

/// A boss has noticed a snake: its own music and a warning.
boss_start = function(_b)
{
    play_music(_b.music);
    clear_messages();
    say("WATCH OUT! IT'S " + _b.boss_name + "!", 150);
    say("IT HOLDS A LETTER OF THE WORD", 120);
};

boss_defeated = function(_name)
{
    play_sfx(sfx.boss_win);
    play_music(lvl.music);
    clear_messages();
    say(_name + " IS BEATEN! GRAB THE LETTER!", 180);
};

/// A snake went through the open door: the level is done for both. Each snake still in
/// gets its own bonus: letters, time, and 500 for every miss it saved.
level_complete = function()
{
    if (net_mode == "client")
    {
        // The joiner reached the open door: ask the host (once in a while, not every step).
        if (frame - net_door_last > 30) { net_door_last = frame; net_event({ t: "door" }); }
        return;
    }
    state = "clear";
    clear_t = 0;
    // Each snake's own bonus: 1000 for every letter of the word it found, the time bonus, and
    // 500 for every miss left on the bar, less its own wrong letters. (Alone it's all one
    // snake's; with two, the one that did more gets more.)
    var _time = max(0, 300 - floor(level_time / 60)) * 10;
    for (var _k = 0; _k < array_length(pl); _k++)
    {
        var _p = pl[_k];
        _p.bonus = _p.out ? 0 : 1000 * _p.found_n + _time + max(0, MAX_MISSES - _p.wrong_n) * 500;
        _p.shown = 0;
    }
    xmas_clear_music();
    with (obj_player) { vx = 0; vy = 0; }
};

// ---------- Online (step 2: the connection test screen, O on the title) ----------
net = instance_create_layer(0, 0, "Instances", obj_net);
online_mode = "menu";   // menu | type_ip | type | room
online_ip = "";
online_code = "";

// ---------- Online game (step 3) ----------
// The host runs the world: creatures, bosses, items, the word, and both snakes' score,
// lives, hearts and misses. Each PC runs its own snake, so its keys answer at once.
// About 30 times a second each side sends where its snake is; the host also sends the
// creatures, the boss projectiles and the scores. Things that must not get lost (a letter
// taken, a hit, a respawn, a new level) are numbered events, sent again in every packet
// until the other side confirms them.
net_mode = "";          // "" (offline) | host | client
my_pid = 0;             // the snake this PC plays: the host is P1, the joiner P2
net_next_id = 1000;     // ids for things made during play (level spawns use their index)
ev_out = [];            // events not yet confirmed: { s: number, j: json }
ev_seq = 0;
ev_in_last = 0;         // the last event applied from the other side
net_level_serial = 0;   // counts level starts, so the joiner can ignore an old level's world
net_sent_state = "";
net_tick_no = 0;
net_peer_tick = -1;     // the newest packet applied from the other side
net_snap_count = 0;     // joiner: world updates applied
net_gone = {};          // joiner: projectiles already used up here
net_lobby_sent = -1;
net_lobby_c = 0;        // joiner: the host's snake choice
// Online pause: pausing stops both games. The other player is told who paused, and only
// the one who paused can carry on (if both paused, play waits for both).
net_pause_me = false;
net_pause_peer = false;
net_door_last = -1000;
net_buf = buffer_create(2048, buffer_grow, 1);
chat_init();            // online chat: see scr_chat
notes_init();           // F3 developer notes: see scr_notes

/// The room connected: online play starts with this PC as host or joiner.
net_begin = function(_role)
{
    net_mode = (_role == "host") ? "host" : "client";
    my_pid = (_role == "host") ? 0 : 1;
    ev_out = [];
    ev_seq = 0;
    ev_in_last = 0;
    net_peer_tick = -1;
    net_sent_state = "";
    net_lobby_sent = -1;
    net_gone = {};
    // The host picks the words: it needs to know which ones the joiner has unlocked.
    words_peer = {};
    if (net_mode == "client") net_event({ t: "words", w: words_to_bits(words_got) });
};

net_end = function()
{
    net_mode = "";
    my_pid = 0;
    ev_out = [];
    words_peer = {};
    if (net_pause_me || net_pause_peer) audio_resume_all();
    net_pause_me = false;
    net_pause_peer = false;
    net_note_peer = false;
    chat_reset();
};

/// Online: this PC pauses (or carries on). Both games stop while either player has paused.
net_pause = function(_on)
{
    if (net_pause_me == _on) return;
    net_pause_me = _on;
    net_event({ t: "pause", on: _on });
};

/// Online: makes the state match the pauses (called every step during a level).
net_pause_sync = function()
{
    if (net_mode == "" || (state != "play" && state != "paused")) return;
    var _want = (net_pause_me || net_pause_peer) ? "paused" : "play";
    if (_want == state) return;
    state = _want;
    if (_want == "paused") audio_pause_all(); else audio_resume_all();
};

/// Leaves the online game for the title screen.
net_leave = function()
{
    net.stop();
    net_end();
    load_level(0, false);
    state = "online";
    online_mode = "menu";
};

/// Queues event _e (a struct) for the other PC.
net_event = function(_e)
{
    if (net_mode == "") return;
    ev_seq++;
    array_push(ev_out, { s: ev_seq, j: json_stringify(_e) });
};

/// The host gives an item made during play (a gem from a creature, a boss's letter) an id
/// and tells the joiner about it.
net_spawned = function(_inst, _kind)
{
    if (net_mode != "host") return;
    _inst.net_id = net_next_id++;
    net_event({ t: "spawn", i: _inst.net_id, o: _kind, x: _inst.x, y: _inst.y, ch: (_kind == "letter") ? _inst.ch : "" });
};

/// The host tells the joiner which level, word and letters to play.
net_send_level = function()
{
    var _letters = [];
    with (obj_letter) array_push(_letters, [net_id, ch]);
    net_event({ t: "level", i: level_index, ser: net_level_serial, word: word, ch: _letters, c: character });
};

/// The instance of _obj with id _nid, or noone.
net_find = function(_obj, _nid)
{
    var _r = noone;
    with (_obj) if (net_id == _nid) { _r = id; break; }
    return _r;
};

/// An event from the other PC.
net_apply_event = function(_e)
{
    switch (_e.t)
    {
        // ----- from the host -----
        case "lobby":
            net_lobby_c = _e.c;
            break;

        // ----- from the joiner, as it connects -----
        case "words":
            words_peer = words_from_bits(_e.w);
            break;

        case "level":
            character = _e.c;
            players_n = 2;
            if (array_length(pl) != 2) pl = [make_player(0, character), make_player(1, 1 - character)];
            for (var _k = 0; _k < 2; _k++) pl[_k].out = false;
            level_index = _e.i;
            net_level_serial = _e.ser;
            net_gone = {};
            load_level(level_index, true);
            word = _e.word;
            guessed = "";
            for (var _k = 0; _k < array_length(_e.ch); _k++)
            {
                var _l = net_find(obj_letter, _e.ch[_k][0]);
                if (_l != noone) _l.ch = _e.ch[_k][1];
            }
            // Spots the host left empty (a short word).
            with (obj_letter) if (ch == "?") instance_destroy();
            with (obj_enemy) net_seen = other.net_snap_count;
            state = "play";
            if (net_pause_me || net_pause_peer) audio_resume_all();
            net_pause_me = false;
            net_pause_peer = false;
            clear_messages();
            break;

        // ----- from either side -----
        case "chat":
            chat_receive(_e.m);
            break;

        case "note":
            // The other player is writing a developer note (or has finished): see scr_notes.
            net_note_peer = _e.on;
            break;

        case "pause":
            // The other player paused (or carried on): see net_pause_sync.
            net_pause_peer = _e.on;
            break;

        case "state":
            state = _e.s;
            if (state == "clear") { xmas_clear_music(); with (obj_player) if (!remote) { vx = 0; vy = 0; } }
            else if (state == "gameover") stop_music();
            else if (state == "victory") xmas_clear_music();
            break;

        case "say":
            if (array_length(pl) == 2) say(_e.m, _e.f, pl[my_pid]);
            break;

        case "respawn":
            if (array_length(pl) == 2 && instance_exists(pl[my_pid].inst))
            {
                with (pl[my_pid].inst)
                {
                    x = _e.x;
                    y = _e.y;
                    vx = 0;
                    vy = 0;
                    invuln = 120;
                    ball = false;
                    boost_t = 0;
                    hidden = false;
                    reset_body();
                }
            }
            break;

        case "out":
            if (array_length(pl) == 2)
            {
                if (instance_exists(pl[my_pid].inst)) instance_destroy(pl[my_pid].inst);
                pl[my_pid].inst = noone;
                pl[my_pid].out = true;
            }
            break;

        case "egg":
            // A snake ran out of lives and is a Snake Egg (ours: we watch our friend).
            if (array_length(pl) == 2)
            {
                var _ep = pl[_e.p];
                if (instance_exists(_ep.inst)) instance_destroy(_ep.inst);
                _ep.inst = noone;
                _ep.out = true;
                make_box_egg(_e.p, _e.x, _e.y);
            }
            break;

        case "revive":
            if (array_length(pl) == 2) revive_player(_e.p, _e.x, _e.y);
            break;

        case "took":
            // The host's snake took an item (or the host confirmed ours): show it going.
            var _it = net_find(obj_pickup, _e.i);
            if (_it != noone) with (_it) { client_fx(noone); instance_destroy(); }
            break;

        case "kill":
            net_gone[$ string(_e.i)] = true;
            var _en = net_find(obj_enemy, _e.i);
            if (_en != noone)
            {
                burst(_en.x, _en.y, make_colour_rgb(255, 230, 90), 16);
                play_sfx(sfx.pop);
                if (object_is_ancestor(_en.object_index, obj_boss)) play_music(lvl.music);
                instance_destroy(_en);
            }
            break;

        case "bhit":
            // A hit the host counted (either snake's: the joiner's own only shows now).
            var _bo = net_find(obj_enemy, _e.i);
            if (_bo != noone) { play_sfx(sfx.boss_hit); _bo.hit_flash_at = frame; burst(_bo.x, _bo.y - 10, make_colour_rgb(255, 230, 90), 10); }
            break;

        case "spawn":
            var _it = instance_create_layer(_e.x, _e.y, "Instances", (_e.o == "letter") ? obj_letter : obj_gem);
            _it.net_id = _e.i;
            if (_e.o == "letter") _it.ch = _e.ch;
            break;

        case "smash":
            smash_tile(_e.x, _e.y, (net_mode == "host" && array_length(pl) == 2) ? pl[1] : undefined);
            break;

        // ----- either way -----
        case "shatch":
            // The other PC's snake hatched the super egg. If both hatched it at once, the
            // host's snake counts, so the joiner takes the host's word.
            var _se = net_find(obj_super_egg, _e.i);
            if (_se != noone)
            {
                if (!_se.hatched) with (_se) hatch(_e.by);
                else if (net_mode == "client") _se.hatcher = _e.by;
            }
            break;

        case "ehit":
            // The other PC's snake hit a Snake Egg: show the crack here too.
            with (obj_box_egg) if (pid == _e.p && hits < _e.n) { hits = _e.n; show_hit(); }
            break;

        // ----- from the joiner -----
        case "ebreak":
            // The joiner's snake broke the host's snake's egg: bring it back where the egg was.
            var _eg = noone;
            with (obj_box_egg) if (pid == _e.p) _eg = id;
            if (_eg != noone) revive_player(_e.p, _eg.x, _eg.y);
            else if (_e.p < array_length(pl) && pl[_e.p].out) revive_player(_e.p, pl[_e.p].checkpoint_x, pl[_e.p].checkpoint_y);
            break;

        case "collect":
            var _it = net_find(obj_pickup, _e.i);
            var _by = (array_length(pl) == 2) ? pl[1].inst : noone;
            if (_it != noone && instance_exists(_by)) with (_it) collect_now(_by);
            break;

        case "hit":
            var _en = net_find(obj_enemy, _e.i);
            var _by = (array_length(pl) == 2) ? pl[1].inst : noone;
            if (_en != noone && instance_exists(_by)) with (_en)
            {
                // (A boss's safe time depends on the blow: twice as long after a stomp.)
                var _boss = object_is_ancestor(object_index, obj_boss);
                if (_boss)
                {
                    tongue_blow = variable_struct_exists(_e, "tg") && _e.tg == 1;
                    stomp_blow = variable_struct_exists(_e, "st") && _e.st == 1;
                }
                kill(_e.d, _by);
                if (_boss && instance_exists(id)) { tongue_blow = false; stomp_blow = false; }
            }
            break;

        case "dsfx":
            // A snake lost a life on the host's PC: the joiner hears it too.
            play_sfx(sfx.die);
            break;

        case "hurt":
            if (array_length(pl) == 2 && instance_exists(pl[1].inst)) hurt_player(pl[1].inst);
            break;

        case "died":
            if (array_length(pl) == 2 && instance_exists(pl[1].inst)) player_died(pl[1].inst);
            break;

        case "hazard":
            var _h = net_find(obj_hazard, _e.i);
            if (_h != noone) instance_destroy(_h);
            break;

        case "kick":
            // The other PC's snake kicked the perched spring off its ledge.
            with (obj_spring) if (perched) kick(_e.d, false);
            break;

        case "switch":
            // The other PC's snake pulled a switch: the gates open here too.
            with (obj_switch) pull(false);
            break;

        case "umb":
            // A snake on the other PC bounced on an umbrella.
            var _um = net_find(obj_umbrella, _e.i);
            if (_um != noone) with (_um) fold();
            break;

        case "flag":
            if (array_length(pl) == 2) { pl[1].checkpoint_x = _e.x; pl[1].checkpoint_y = _e.y; }
            break;

        case "door":
            if (state == "play" && word_is_solved(word, guessed)) level_complete();
            break;

        case "shake":
            shake_t = max(shake_t, _e.f);
            break;
    }
};

/// The host's world, written into buffer _b: the word so far, both snakes' scores and
/// lives, every creature and every boss projectile.
net_write_world = function(_b)
{
    buffer_write(_b, buffer_u16, net_level_serial);
    buffer_write(_b, buffer_string, guessed);
    buffer_write(_b, buffer_u8, array_length(pl));
    for (var _k = 0; _k < array_length(pl); _k++)
    {
        var _p = pl[_k];
        buffer_write(_b, buffer_u32, _p.score_now);
        buffer_write(_b, buffer_u8, max(0, _p.lives_left));
        buffer_write(_b, buffer_u8, max(0, _p.hearts));
        buffer_write(_b, buffer_u16, _p.gems);
        buffer_write(_b, buffer_u8, _p.misses);
        buffer_write(_b, buffer_string, _p.miss_letters);
        buffer_write(_b, buffer_u8, _p.out ? 1 : 0);
        buffer_write(_b, buffer_u32, _p.bonus);
        buffer_write(_b, buffer_u32, _p.shown);
    }
    var _en = [];
    with (obj_enemy) if (net_id >= 0) array_push(_en, id);
    buffer_write(_b, buffer_u16, array_length(_en));
    for (var _i = 0; _i < array_length(_en); _i++)
    {
        with (_en[_i])
        {
            var _boss = object_is_ancestor(object_index, obj_boss);
            buffer_write(_b, buffer_u16, net_id);
            // Which kind of creature, so the joiner can make ones born during play (nests).
            buffer_write(_b, buffer_u16, object_index);
            buffer_write(_b, buffer_s16, round(x));
            buffer_write(_b, buffer_s16, round(y));
            buffer_write(_b, buffer_s8, facing);
            buffer_write(_b, buffer_u8, floor(image_index) mod 256);
            buffer_write(_b, buffer_u8, _boss ? clamp(hurt_t, 0, 255) : 0);
            buffer_write(_b, buffer_u8, _boss ? (active ? 1 : 0) : 0);
            buffer_write(_b, buffer_u8, _boss ? clamp(hp, 0, 255) : 0);
            buffer_write(_b, buffer_u8, (_boss && is_attacking()) ? 1 : 0);
        }
    }
    var _hz = [];
    with (obj_hazard) if (net_id >= 0) array_push(_hz, id);
    buffer_write(_b, buffer_u16, array_length(_hz));
    for (var _i = 0; _i < array_length(_hz); _i++)
    {
        with (_hz[_i])
        {
            buffer_write(_b, buffer_u16, net_id);
            buffer_write(_b, buffer_u16, sprite_index);
            buffer_write(_b, buffer_s16, round(x));
            buffer_write(_b, buffer_s16, round(y));
            buffer_write(_b, buffer_s16, round(image_angle) mod 360);
        }
    }
};

/// The joiner reads the host's world from buffer _b and mirrors it.
net_read_world = function(_b)
{
    var _ser = buffer_read(_b, buffer_u16);
    var _guessed = buffer_read(_b, buffer_string);
    var _np = buffer_read(_b, buffer_u8);
    for (var _k = 0; _k < _np; _k++)
    {
        // Read in order into locals (the layout net_write_world uses).
        var _score = buffer_read(_b, buffer_u32);
        var _lives = buffer_read(_b, buffer_u8);
        var _hearts = buffer_read(_b, buffer_u8);
        var _gems = buffer_read(_b, buffer_u16);
        var _misses = buffer_read(_b, buffer_u8);
        var _ml = buffer_read(_b, buffer_string);
        var _out = buffer_read(_b, buffer_u8) == 1;
        var _bonus = buffer_read(_b, buffer_u32);
        var _shown = buffer_read(_b, buffer_u32);
        if (_k < array_length(pl) && array_length(pl) == 2)
        {
            var _p = pl[_k];
            _p.score_now = _score;
            _p.lives_left = _lives;
            _p.hearts = _hearts;
            _p.gems = _gems;
            _p.misses = _misses;
            _p.miss_letters = _ml;
            _p.out = _out;
            _p.bonus = _bonus;
            _p.shown = _shown;
        }
    }
    // The rest belongs to one level: skip it if it's from a level we've left.
    if (_ser != net_level_serial || (state != "play" && state != "clear")) return;
    net_snap_count++;

    if (_guessed != guessed)
    {
        var _was = word_is_solved(word, guessed);
        guessed = _guessed;
        var _now = word_is_solved(word, guessed);
        with (obj_door) open = _now;
        if (_now && !_was) { unlock_word(); play_sfx(sfx.door); }
    }

    var _map = {};
    with (obj_enemy) _map[$ string(net_id)] = id;
    var _ne = buffer_read(_b, buffer_u16);
    repeat (_ne)
    {
        var _id = buffer_read(_b, buffer_u16);
        var _obj = buffer_read(_b, buffer_u16);
        var _x = buffer_read(_b, buffer_s16);
        var _y = buffer_read(_b, buffer_s16);
        var _f = buffer_read(_b, buffer_s8);
        var _ix = buffer_read(_b, buffer_u8);
        var _ht = buffer_read(_b, buffer_u8);
        var _ac = buffer_read(_b, buffer_u8) == 1;
        var _hp = buffer_read(_b, buffer_u8);
        var _atk = buffer_read(_b, buffer_u8) == 1;
        var _en = _map[$ string(_id)];
        if (is_undefined(_en) || !instance_exists(_en))
        {
            // A creature born during play (a bat or little mole from a nest): make it here
            // too, unless this PC already knocked it out.
            if (variable_struct_exists(net_gone, string(_id)) || !object_exists(_obj) || !object_is_ancestor(_obj, obj_enemy) || object_is_ancestor(_obj, obj_boss)) continue;
            _en = instance_create_layer(_x, _y, "Instances", _obj);
            _en.net_id = _id;
            _en.net_tx = _x;
            _en.net_ty = _y;
        }
        with (_en)
        {
            net_tx = _x;
            net_ty = _y;
            facing = _f;
            image_index = _ix;
            net_seen = other.net_snap_count;
            if (object_is_ancestor(object_index, obj_boss))
            {
                hurt_t = _ht;
                hp = _hp;
                net_attacking = _atk;
                if (_ac != active) other.play_music(_ac ? music : other.lvl.music);
                active = _ac;
            }
        }
    }
    // A creature the host no longer has (knocked out by its snake) goes here too.
    with (obj_enemy) if (other.net_snap_count - net_seen > 4) instance_destroy();

    var _seen = {};
    var _nh = buffer_read(_b, buffer_u16);
    repeat (_nh)
    {
        var _id = buffer_read(_b, buffer_u16);
        var _spr = buffer_read(_b, buffer_u16);
        var _x = buffer_read(_b, buffer_s16);
        var _y = buffer_read(_b, buffer_s16);
        var _a = buffer_read(_b, buffer_s16);
        var _key = string(_id);
        _seen[$ _key] = true;
        if (variable_struct_exists(net_gone, _key)) continue;
        var _h = net_find(obj_hazard, _id);
        if (_h == noone)
        {
            _h = instance_create_layer(_x, _y, "Instances", obj_hazard);
            _h.net_id = _id;
            _h.sprite_index = _spr;
        }
        _h.net_tx = _x;
        _h.net_ty = _y;
        _h.image_angle = _a;
    }
    with (obj_hazard) if (!variable_struct_exists(_seen, string(net_id))) instance_destroy();
};

/// A packet of game data from the other PC (called by obj_net).
net_receive = function(_b, _off, _size)
{
    if (net_mode == "") return;
    buffer_seek(_b, buffer_seek_start, _off);
    var _kind = buffer_read(_b, buffer_u8);
    var _tick = buffer_read(_b, buffer_u32);
    var _ack = buffer_read(_b, buffer_u32);
    // Events the other side has confirmed needn't be sent again.
    for (var _i = array_length(ev_out) - 1; _i >= 0; _i--) if (ev_out[_i].s <= _ack) array_delete(ev_out, _i, 1);
    // New events, strictly in order (a gap waits for the resend).
    var _n = buffer_read(_b, buffer_u8);
    repeat (_n)
    {
        var _s = buffer_read(_b, buffer_u32);
        var _j = buffer_read(_b, buffer_string);
        if (_s == ev_in_last + 1)
        {
            ev_in_last = _s;
            var _e = undefined;
            try { _e = json_parse(_j); } catch (_x) { _e = undefined; }
            if (is_struct(_e)) net_apply_event(_e);
        }
    }
    if (_tick <= net_peer_tick) return;     // an older packet that arrived late
    net_peer_tick = _tick;
    var _snake = net_read_snake(_b);
    var _peer = 1 - my_pid;
    if (!is_undefined(_snake) && array_length(pl) == 2 && instance_exists(pl[_peer].inst)) net_apply_snake(pl[_peer].inst, _snake);
    if (_kind == 1 && net_mode == "client") net_read_world(_b);
};
net.on_game = net_receive;

/// Every other step: sends our snake (and, from the host, the world) with every event the
/// other side hasn't confirmed yet. Called at the end of each step.
net_update = function()
{
    if (net_mode == "") return;
    if (net.state != "connected")
    {
        if (state == "play" || state == "paused" || state == "clear" || state == "gameover" || state == "victory") { state = "netlost"; stop_music(); }
        net_end();
        return;
    }
    net_tick_no++;
    if (net_mode == "host")
    {
        if (state != net_sent_state)
        {
            if (state == "clear" || state == "gameover" || state == "victory") net_event({ t: "state", s: state });
            net_sent_state = state;
        }
        if (net_lobby_sent != character) { net_lobby_sent = character; net_event({ t: "lobby", c: character }); }
    }
    if (net_tick_no mod 2 != 0) return;

    var _b = net_buf;
    buffer_seek(_b, buffer_seek_start, 0);
    buffer_write(_b, buffer_u8, (net_mode == "host") ? 1 : 2);
    buffer_write(_b, buffer_u32, net_tick_no);
    buffer_write(_b, buffer_u32, ev_in_last);
    var _n = min(array_length(ev_out), 12);
    buffer_write(_b, buffer_u8, _n);
    for (var _i = 0; _i < _n; _i++)
    {
        buffer_write(_b, buffer_u32, ev_out[_i].s);
        buffer_write(_b, buffer_string, ev_out[_i].j);
    }
    var _me = (array_length(pl) == 2 && (state == "play" || state == "paused" || state == "clear")) ? pl[my_pid].inst : noone;
    net_write_snake(_b, _me);
    if (net_mode == "host") net_write_world(_b);
    net.send_game(_b, 0, buffer_tell(_b));
};

// Christmas (every December): see scr_xmas, which also has the switch to turn it on and off.
xmas_init();

// Start on the title screen, over level 1's scenery.
load_level(0, false);
