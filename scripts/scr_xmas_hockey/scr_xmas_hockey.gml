/// HISS-MAS HOCKEY: a secret game (see "The secret game" below), a hockey match for two snakes
/// on one PC (or online: see scr_xmas_skate_net), on the rink of the winter fair, with the stand full. First to 3 goals wins; after 3 minutes it ends as it stands,
/// a draw too.
///
/// The snakes skate wherever they want. Each holds its stick, a candy cane, in its mouth, with its tongue round it. Player 1's goal
/// is on the left, player 2's on the right.
///     Tongue with the puck: shoots, the longer it was held the harder; Up and Down choose the corner of the goal. Without the
///         puck: hits it if it's there, or knocks it off the other snake's stick. One shot in ten at the goal flies too high (HOCKEY_LOB).
///     Dash: a short sprint, that knocks the other snake over.
///     The puck: a candy-cane snake, curled up and hard as a peppermint.
///     The goalkeepers: two Krampuses, distant relatives of the Bumbles, taller than their goals, with belts and gloves in their snakes'
///         colours. How much of what they reach they stop: HOCKEY_STOP and HOCKEY_FEET. Now and then one rings his bell and raises a quick wall of frost in the way of a shot, or freezes his crease and the rival in it.
///     The Bumbles: friendly baby yetis, who stand about. A snake that comes near gets a hug: it loses the puck, and is held for a
///         bit. A puck that comes near they grab, run about with, and kick away.
/// Before the first match there's an intro (move_intro and draw_intro): the crowd fills the fair's stand, balloons lift the
/// carousel off, the ice machine lays the hockey rink, and the goals, the goalkeepers, the Bumbles, the snakes with their gear and
/// the referee with the puck come in. Jump skips it.
///
/// HissHockey is a HissSkate (for its at(), the snakes' bodies, the stand, the fair) with play, and most drawing, of its own. A place
/// on the ice is (x, y) as there, the middle at (0, 0). The pictures spr_xmas_hockey and spr_xmas_hockeyrail are drawn with
/// the same numbers (the HOCKEY_ ones in art_src/make_xmas_art.py): change both together.
// (size is that of the level: these only work in HissHockey.)

// ---------- The secret game ----------
//
// The hockey match has no card and no medal, and nothing in the game tells of it, until the last race of the skating (THE SNOWMAN
// SPEEDWAY) is over. Then, after its results, comes a page that offers the match: play it, back to WHERE TO?, or on to the
// credits. Key 0 on the skating's card starts it too, at any time (nothing has to be unlocked), which no text says.
// Online the host chooses on the page, and its friend sees it too.

// (Alone on a phone there is no WHERE TO?: the way back is to the cards. See xmas_alone.)
#macro HOCKEY_PAGE_ITEMS ["PLAY ICE HOCKEY", xmas_alone() ? "GO BACK TO THE GAMES" : "GO BACK TO WHERE TO?", "CONTINUE WITH CREDITS"]

/// True if key 0 was pressed: on the skating's card it starts the match.
function xmas_hockey_key() { return keyboard_check_pressed(ord("0")) || keyboard_check_pressed(vk_numpad0); }

/// True if the page comes after _race: it's the last one.
function xmas_hockey_page_after(_race) { return _race.level == xmas_skate_races() - 1; }

/// What snake _who (0 Peto, 1 Sockee, ARI) has on for the match: [picture, which one of it] of its helmet, its stick and its banner.
function xmas_hockey_gear(_who)
{
    static _all =
    [
        { helmet: [spr_xmas_helmet, 0], stick: [spr_xmas_hockeystick, 0], banner: [spr_xmas_banner, 0] },
        { helmet: [spr_xmas_helmet, 1], stick: [spr_xmas_hockeystick, 1], banner: [spr_xmas_banner, 1] },
        { helmet: [spr_xmas_arihelmet, 0], stick: [spr_xmas_aristick, 0], banner: [spr_xmas_aribanner, 0] },
    ];
    return _all[_who];
}

/// One step of the last race's results, and of the page after them (obj_game). False if it isn't time for them. The page is there
/// while the race has a page_pick: which of its items is chosen.
function xmas_hockey_page_step(_race, _menu)
{
    if (_race.phase != "over" || !xmas_hockey_page_after(_race)) return false;
    with (obj_game)
    {
        _race.over_t++;
        _race.move_bits();
        var _join = xmas_net_joiner(), _pick = _race[$ "page_pick"];
        if (is_undefined(_pick))
        {
            // The results: Enter or Esc goes on (not straight away: Enter's helpers, Space and A, are Jump too), or they do by themselves.
            if (_join || (_race.over_t < XMAS_END_WAIT && (_race.over_t <= 70 || (!_menu.ok && !_menu.back)))) return true;
            _race.page_pick = 0;
            xmas_sfx("magic");
            xmas_hockey_page_tell(_race, "");
            return true;
        }
        if (_menu.back) { xmas_hockey_page_tell(_race, "where"); xmas_hockey_page_go("where"); return true; }
        if (_join) return true;
        // (While the chat has the keyboard _menu has no up and down.)
        var _turn = ((_menu[$ "down"] ?? false) ? 1 : 0) - ((_menu[$ "up"] ?? false) ? 1 : 0), _n = array_length(HOCKEY_PAGE_ITEMS);
        if (_turn != 0)
        {
            _race.page_pick = (_pick + _turn + _n) mod _n;
            play_sfx(sfx.select);
            xmas_hockey_page_tell(_race, "");
        }
        else if (_menu.ok)
        {
            switch (_pick)
            {
                case 0:
                    xmas_sfx("jingle");
                    if (net_mode != "") xmas_skate_net_begin(xmas_skate_races()); else xmas_skate_start(xmas_skate_races());
                    break;
                case 1: xmas_hockey_page_tell(_race, "where"); xmas_hockey_page_go("where"); break;
                case 2: xmas_hockey_page_tell(_race, "credits"); xmas_hockey_page_go("credits"); break;
            }
        }
    }
    return true;
}

/// Online: tells the other PC what is chosen on the page, or (_go) where both go from it.
function xmas_hockey_page_tell(_race, _go)
{
    if (obj_game.net_mode != "") obj_game.net_event({ t: "xw", k: "page", n: _race.serial, p: _race.page_pick, go: _go });
}

/// What the other PC says about the page. False if _e is about something else.
function xmas_hockey_page_event(_race, _e)
{
    if (_e.k != "page") return false;
    if (_e.go != "") { xmas_hockey_page_go(_e.go); return true; }
    if (is_undefined(_race[$ "page_pick"])) xmas_sfx("magic"); else obj_game.play_sfx(obj_game.sfx.select);
    _race.page_pick = _e.p;
    _race.phase = "over";       // (if that hasn't got here yet)
    return true;
}

/// From the page to WHERE TO? ("where") or to the "credits".
function xmas_hockey_page_go(_where)
{
    if (_where == "credits") { obj_game.xmas.cpu = 0; xmas_outro_start(); return; }
    with (obj_game)
    {
        if (net_mode != "")
        {
            // (WHERE TO? is a page of the room, also if the race was started from the usual one.)
            xmas_event_net_close();
            xmas.from_page = true;
            xmas.room_page = "xmas_pick";
            play_sfx(sfx.select);
            return;
        }
        xmas_skate_free();
        xmas_games_back();
        menu_page = xmas_alone() ? "xmas_games" : "xmas_pick";
    }
}

/// On the page: the stick of snake _who, from its open mouth at (_x, _y) to the ice at (_tx, _ty), with its tongue coiled round it. _face: 1 or -1.
function xmas_hockey_page_stick(_who, _x, _y, _tx, _ty, _face)
{
    static _dark = make_colour_rgb(140, 10, 40), _pink = make_colour_rgb(255, 90, 130);
    var _ang = point_direction(_x, _y, _tx, _ty), _up = _ang + 90 * _face, _stick = xmas_hockey_gear(_who).stick;
    for (var _front = 0; _front < 2; _front++)
    {
        // (The stick only from where it's held, 34 along its picture: the end behind that would be over the eye.)
        if (_front) draw_sprite_general(_stick[0], _stick[1], 34, 0, 130, 48, _x + lengthdir_x(21.6, _up), _y + lengthdir_y(21.6, _up),
            point_distance(_x, _y, _tx, _ty) / 94, 0.6 * _face, _ang, c_white, c_white, c_white, c_white, 1);
        // The tongue, a coil: the half of each turn that is behind the stick, then the half before it.
        for (var _l = 0; _l < 2; _l++)
        {
            draw_set_colour((_l == 0) ? _dark : _pink);
            for (var _n = -40; _n <= 560; _n += 8)
            {
                if ((dsin(_n) >= 0) != (_front == 1)) continue;
                var _along = _n * 0.034, _off = -dcos(_n) * 5.4, _size = 2.9 - max(0, _n - 440) * 0.008;
                draw_circle(_x + lengthdir_x(_along, _ang) + lengthdir_x(_off, _up), _y + lengthdir_y(_along, _ang) + lengthdir_y(_off, _up), _size - _l * 0.9, false);
            }
        }
    }
    draw_set_colour(c_white);
}

/// Draws the page (640 x 360). False if it isn't there.
function xmas_hockey_page_draw(_race)
{
    if (_race.phase != "over" || is_undefined(_race[$ "page_pick"])) return false;
    with (obj_game)
    {
        var _hint = make_colour_rgb(190, 210, 255), _join = xmas_net_joiner();
        draw_clear(make_colour_rgb(28, 24, 76));
        xmas_page_back();
        // The ice, with the two snakes ready for the puck.
        draw_set_colour(make_colour_rgb(134, 176, 236));
        draw_ellipse(150, 136, 490, 206, false);
        draw_set_colour(make_colour_rgb(200, 224, 250));
        draw_ellipse(157, 139, 483, 201, false);
        draw_set_colour(make_colour_rgb(226, 96, 110));
        draw_line_width(320, 140, 320, 200, 3);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 2; _i++)
        {
            var _sn = xmas.snakes[_race.snakes[_i].who], _f = 1 - _i * 2, _x = 320 - _f * 84, _y = 160 - abs(sin(frame * 0.07 + _i * 1.5)) * 6;
            draw_sprite_ext(_sn.bare_head, 2, _x, _y, _f * 1.6, 1.6, 0, c_white, 1);
            var _helmet = xmas_hockey_gear(_race.snakes[_i].who).helmet;
            draw_sprite_ext(_helmet[0], _helmet[1], _x, _y, _f * 0.8, 0.8, 0, c_white, 1);
            xmas_hockey_page_stick(_race.snakes[_i].who, _x + _f * 23, _y + 9, 320 - _f * 17, 187, _f);
        }
        draw_sprite_ext(spr_xmas_hisspuck, 0, 320, 188, 0.4, 0.45, 0, c_white, 1);
        draw_set_alpha(0.55);
        for (var _i = 0; _i < 50; _i++) draw_circle((_i * 71.9 + sin(frame * 0.01 + _i) * 24 + 640) mod 640, (_i * 47.3 + frame * (0.3 + (_i mod 4) * 0.12)) mod 360, 0.8 + (_i mod 3) * 0.5, false);
        draw_set_alpha(1);

        xmas_rainbow_text(320, 24, "WELL SKATED!", 0.9);
        body_text(320, 66, "You proved your ice skating skills, and now you are able to play", c_white, fa_center);
        hud_text(320, 83, "ICE HOCKEY", 0.6, fa_center, make_colour_rgb(255, 230, 120));
        hud_text(320, 218, "WANT TO PLAY?", 0.45, fa_center);
        menu_list(320, 246, HOCKEY_PAGE_ITEMS, _race.page_pick, 24, 0.45);
        if (_join) body_text(320, 322, "Your friend (the host) chooses.", make_colour_rgb(160, 255, 140), fa_center);
        body_text(320, 338, (_join ? "" : touch_hint("Up / Down: choose    " + xmas_hint_key("Enter", "A") + ": OK    ")) + touch_hint(xmas_hint_key("Esc", "B") + (xmas_alone() ? ": back to the games" : ": back to WHERE TO?")), _hint, fa_center);
    }
    return true;
}
#macro HOCKEY_X (440 * size)            // half the rink's length, to the boards...
#macro HOCKEY_Y (286 * size)            // ... half its width...
#macro HOCKEY_ROUND (140 * size)        // ... and how round its corners are
#macro HOCKEY_GOAL (350 * size)         // how far from the middle the goal lines are
#macro HOCKEY_MOUTH (108 * size)        // half a goal's width...
#macro HOCKEY_DEEP 46                   // ... how deep it is...
#macro HOCKEY_HIGH 76                   // ... and how high
#macro HOCKEY_CREASE (134 * size)       // the goalkeeper's half circle
#macro HOCKEY_TIME 10800                // steps of play: 3 minutes
#macro HOCKEY_WIN 3                     // goals that win
#macro HOCKEY_SPEED 4.7                 // a snake's speed...
#macro HOCKEY_LADEN 4.2                 // ... with the puck...
#macro HOCKEY_AIMING 2.8                // ... and while it holds a shot
#macro HOCKEY_DASH 8.4                  // a dash's speed...
#macro HOCKEY_DASH_T 16                 // ... steps...
#macro HOCKEY_DASH_CD 130               // ... and steps until the next one
#macro HOCKEY_STICK 42                  // from the middle of the head to the stick's blade (a bit more when it looks away from the players, to be seen)
#macro HOCKEY_CHARGE 42                 // steps to the hardest shot...
#macro HOCKEY_SOFT 7.5                  // ... the speed of the softest...
#macro HOCKEY_HARD 13.5                 // ... and of the hardest
#macro HOCKEY_KEEP 44                   // a goalkeeper stops what comes this near...
#macro HOCKEY_KEEP_V 2.4                // ... and is so fast
#macro HOCKEY_STOP_HALF 1               // how much of what comes near he stops: of shots at half strength...
#macro HOCKEY_STOP_FULL 0.93            // ... and of the hardest
#macro HOCKEY_FEET 9                    // his weak point, so far to each side: between his feet...
#macro HOCKEY_FEET_HALF 0.88            // ... he stops so much of the ones at half strength...
#macro HOCKEY_FEET_FULL 0.71            // ... and of the hardest
#macro HOCKEY_LOB 0.1                   // how many of the shots at a goal fly too high: onto its bar, or over it
#macro HOCKEY_WALL 28                   // half a frost wall's width...
#macro HOCKEY_WALL_X (152 * size)       // ... how far before the goal line it is, at most...
#macro HOCKEY_WALL_MID 0.58             // ... how often it comes, when it can, for a shot at the middle of the goal...
#macro HOCKEY_WALL_POST 0.36            // ... and for one at a post...
#macro HOCKEY_WALL_T 80                 // ... steps it stands...
#macro HOCKEY_WALL_CD 480               // ... and steps until his next one, at least
#macro HOCKEY_FREEZE 80                 // steps a snake is frozen...
#macro HOCKEY_FREEZE_CD 540             // ... and steps until he can do that again
#macro HOCKEY_SMALL 0.32                // a Bumble's size
#macro HOCKEY_NEAR 74                   // a Bumble notices a snake or the puck this near...
#macro HOCKEY_BUMBLE 4.6                // ... runs so fast...
#macro HOCKEY_HUG 85                    // ... and hugs for so many steps
#macro HOCKEY_INTRO 1240                // steps of the intro

/// Player _pid's controls in the match (of _players on this PC): as ever, with "up" and "dash".
/// (With the touch controls the stick has its own "up", and JUMP is the dash.)
function xmas_hockey_controls(_pid, _players = 2)
{
    var _c = read_controls(_pid, _players), _ks = control_set(_pid, _players);
    if (obj_game.chat_open || obj_game.note_open) { _c.up = false; _c.dash = false; _c.skip = false; return _c; }
    var _t = touch_on() && _ks == "p1", _up = _t && global.touch.play.up, _hop = _t && global.touch.play.jump_held;
    _c.up = _up || (_c.jump_held && !_hop);         // (on a keyboard Jump is Up)
    _c.dash = _c.parry || _c.boost || (_t && global.touch.play.jump_pressed);
    _c.skip = _c.jump_pressed;
    if (!set_uses_pad(_ks)) return _c;
    var _pads = player_pads(_pid, _players);
    _c.up = _up;
    for (var _i = 0; _i < array_length(_pads); _i++) if (gamepad_axis_value(_pads[_i], gp_axislv) < -0.4 || gamepad_button_check(_pads[_i], gp_padu)) _c.up = true;
    _c.dash = _c.dash || _c.jump_pressed;
    return _c;
}

/// A match. _first: player 1's snake (0 Peto, 1 Sockee); _level: which level it is; _intro: true with the intro.
function HissHockey(_first, _level, _intro = true) : HissSkate(_first, _level) constructor
{
    phase = _intro ? "intro" : "ready";
    clock_t = HOCKEY_TIME;
    stop_t = 0;                 // above 0: play is stopped after a goal, until the next face-off
    scorer = -1;                // whose goal that was
    full = true;                // (the supporters sing)
    foot = [];                  // the supporters on foot, beside the stand...
    near = [];                  // ... and on the near side, their backs to us
    zoom = 1;
    wipe = _intro ? -40 : 1000; // the intro: how far the ice machine has got, on the screen
    lift = _intro ? 0 : 600;    // ... and how high the carousel is
    drop = [_intro ? 420 : 0, _intro ? 420 : 0];        // how high over the ice the goals still are
    puck = { x: 0, y: 0, z: 0, vx: 0, vy: 0, vz: 0, state: "ref", who: -1, turn: 0, spin: 0, by: -1, free_t: 0, shot: 0, lob: 0 };   // state: free | snake | bumble | keeper | ref | net; who: which one; lob: how fast it falls, after a high shot (else 0)
    ref = { x: -118 * size, y: -HOCKEY_Y + 6, face: 1, up: 0, on: false, walk: false };
    keepers = [];
    bumbles = [];
    walls = [];                 // of frost: { x, y, age, k }
    crack = 0;                  // counts the shots

    for (var _i = 0; _i < 2; _i++)
    {
        var _p = snakes[_i], _k = _i * 2 - 1;
        _p.goals = 0;
        _p.shots = 0;
        _p.charge = 0;                          // steps the shot was held
        _p.dash_t = 0;
        _p.dash_cd = 0;
        _p.hug_t = 0;                           // steps left in a Bumble's arms...
        _p.shy_t = 0;                           // ... and until one hugs it again
        _p.ice_t = 0;                           // steps left frozen
        _p.no_t = 0;                            // steps until it can take the puck again
        _p.swing_t = 0;
        _p.aim = 0;
        _p.hat = _intro;                        // true: it still wears its hat; its helmet and stick come later
        _p.helmet_z = 0;
        _p.stick_z = 0;
        array_push(keepers, { k: _k, pid: _i, x: _k * (HOCKEY_GOAL - 24), y: 0, cast_t: 0, save_t: 0, wall_cd: 200, freeze_cd: 200, chill_t: 0, in_t: 0, hold_t: 0, seen: -1, block: -1, slack: 0, show: _intro ? 0 : 1, saves: 0 });
    }

    static controls = function(_p) { return xmas_hockey_controls(_p.pid); };

    // ---------- The rink ----------

    /// How far (_x, _y) is outside the boards (less than 0: inside them), _in further in: { d, nx, ny (the way out) }.
    static fence = function(_x, _y, _in = 0)
    {
        var _cx = HOCKEY_X - HOCKEY_ROUND, _cy = HOCKEY_Y - HOCKEY_ROUND, _r = HOCKEY_ROUND - _in, _qx = abs(_x) - _cx, _qy = abs(_y) - _cy, _sx = (_x < 0) ? -1 : 1, _sy = (_y < 0) ? -1 : 1;
        if (_qx > 0 && _qy > 0) { var _d = max(0.001, point_distance(0, 0, _qx, _qy)); return { d: _d - _r, nx: _qx / _d * _sx, ny: _qy / _d * _sy }; }
        if (_qx > _qy) return { d: _qx - _r, nx: _sx, ny: 0 };
        return { d: _qy - _r, nx: 0, ny: _sy };
    };

    /// Keeps _o ({ x, y, vx, vy }) inside the boards, _room from them; it bounces off by _bounce. How hard it hit them (0: not at all).
    static keep_in = function(_o, _room, _bounce)
    {
        var _f = fence(_o.x, _o.y, _room);
        if (_f.d <= 0) return 0;
        _o.x -= _f.nx * _f.d;
        _o.y -= _f.ny * _f.d;
        var _v = _o.vx * _f.nx + _o.vy * _f.ny;
        if (_v <= 0) return 0;
        _o.vx -= _f.nx * _v * (1 + _bounce);
        _o.vy -= _f.ny * _v * (1 + _bounce);
        return _v;
    };

    /// Pushes _o out of both goals, _room from them, and with _posts only.
    static off_goals = function(_o, _room)
    {
        for (var _k = -1; _k <= 1; _k += 2)
        {
            var _u = _o.x * _k - HOCKEY_GOAL, _in = _u + _room, _out = HOCKEY_DEEP + _room - _u, _side = HOCKEY_MOUTH + _room - abs(_o.y);
            if (_in <= 0 || _out <= 0 || _side <= 0) continue;
            if (_side < _in && _side < _out) { var _s = (_o.y < 0) ? -1 : 1; _o.y += _side * _s; if (_o.vy * _s < 0) _o.vy = 0; }
            else if (_in < _out) { _o.x -= _in * _k; if (_o.vx * _k > 0) _o.vx = 0; }
            else { _o.x += _out * _k; if (_o.vx * _k < 0) _o.vx = 0; }
        }
    };

    /// Where the blade of snake _p's stick is: [x, y].
    static blade = function(_p)
    {
        var _a = _p.h + stick_turn(_p), _r = HOCKEY_STICK + max(0, -dsin(_a)) * 24;
        return [_p.x + dcos(_a) * _r, _p.y + dsin(_a) * _r];
    };

    /// How far the stick is turned from the way the snake looks: back while it holds a shot, and round as it hits.
    static stick_turn = function(_p)
    {
        if (_p.swing_t > 0) return dsin((14 - _p.swing_t) / 14 * 180) * 46 * _p.face;
        return -min(1, _p.charge / HOCKEY_CHARGE) * 34 * _p.face;
    };

    // ---------- Playing ----------

    static step = function()
    {
        t++;
        if (shake > 0) shake--;
        for (var _i = 0; _i < array_length(cheer); _i++) if (cheer[_i] > 0) cheer[_i]--;
        for (var _i = array_length(marks) - 1; _i >= 0; _i--) if (--marks[_i].life <= 0) array_delete(marks, _i, 1);
        if (phase == "intro") { move_intro(); return; }
        if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            if (t == 180) { phase = "go"; t = 0; face_off(); }
        }
        if (phase == "go" && winner < 0)
        {
            if (stop_t > 0) move_stop();
            else if (--clock_t <= 0) { clock_t = 0; if (decides) finish((snakes[0].goals == snakes[1].goals) ? 2 : ((snakes[0].goals > snakes[1].goals) ? 0 : 1)); }
            else if (clock_t <= 600 && clock_t mod 60 == 0) sound("select");
        }
        for (var _i = 0; _i < 2; _i++) move(snakes[_i]);
        if (phase == "go")
        {
            meet();
            for (var _i = 0; _i < array_length(bumbles); _i++) move_bumble(bumbles[_i]);
            for (var _i = 0; _i < 2; _i++) move_keeper(keepers[_i]);
            for (var _i = array_length(walls) - 1; _i >= 0; _i--) if (++walls[_i].age > HOCKEY_WALL_T) { spray(walls[_i].x, walls[_i].y, 14, make_colour_rgb(190, 236, 255), 2.4, 14); array_delete(walls, _i, 1); }
            move_puck();
        }
        move_ref();
        if (winner >= 0) step_end();
        for (var _i = 0; _i < 2; _i++) body(snakes[_i]);
        move_bits();
    };

    /// The referee lets go of the puck.
    static face_off = function()
    {
        sound("flag");
        puck.state = "free";
        puck.x = 0;
        puck.y = 0;
        puck.vx = 0;
        puck.vy = random_range(-1.2, 1.2);
        puck.z = 0;
        puck.vz = 2.4;
        puck.free_t = 0;
        ref.up = 40;
        ref.walk = true;
        for (var _i = 0; _i < 2; _i++) tell(snakes[_i], "GO!", make_colour_rgb(160, 255, 140), 45);
    };

    /// Everybody takes their places for a face-off. (The Bumbles only once they are out of the way.)
    static line_up = function()
    {
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i];
            _p.x = (_i * 2 - 1) * 84;
            _p.y = 0;
            _p.z = 0;
            _p.h = (_i == 0) ? 0 : 180;
            _p.face = 1 - _i * 2;
            _p.vx = 0;
            _p.vy = 0;
            _p.pace = 0;
            _p.charge = 0;
            _p.dash_t = 0;
            _p.hug_t = 0;
            _p.ice_t = 0;
            _p.knock_t = 0;
            _p.spin = 0;
            _p.no_t = 0;
            _p.shy_t = 60;
            for (var _n = 0; _n < array_length(_p.segs); _n++) _p.segs[_n] = [_p.x - _p.face * (_n + 1) * 13, 0, 0];
            keepers[_i].y = 0;
            keepers[_i].hold_t = 0;
            keepers[_i].chill_t = 0;
        }
        for (var _i = 0; _i < array_length(bumbles); _i++) { var _b = bumbles[_i]; if (_b.state != "idle") { _b.state = "home"; _b.cd = max(_b.cd, 100); } }
        walls = [];
        puck.state = "ref";
        puck.vx = 0;
        puck.vy = 0;
    };

    /// After a goal: the joy, then everybody back to the middle, where the referee brings the puck.
    static move_stop = function()
    {
        stop_t--;
        if (stop_t == 110)
        {
            for (var _i = 0; _i < 2; _i++) spray(snakes[_i].x, snakes[_i].y, 16, c_white, 3);
            line_up();
            for (var _i = 0; _i < 2; _i++) spray(snakes[_i].x, snakes[_i].y, 16, c_white, 3);
            ref.walk = false;
            ref.x = 0;
            ref.y = -110;
            ref.up = 0;
        }
        if (stop_t < 110) ref.y = lerp(-110, -16, clamp((110 - stop_t) / 40, 0, 1));
        if (stop_t == 0) face_off();
    };

    /// The referee: brings the puck, and else he watches from the boards.
    static move_ref = function()
    {
        if (ref.up > 0) ref.up--;
        if (puck.state == "ref") { puck.x = ref.x + 2; puck.y = ref.y + 14; puck.z = 6; }
        if (!ref.walk || ref.up > 14) return;
        var _tx = clamp(puck.x * 0.4, -150, 150), _ty = -HOCKEY_Y + 22, _d = point_distance(ref.x, ref.y, _tx, _ty);
        if (_d < 6) return;
        var _v = min(3.4, _d * 0.08);
        ref.x += (_tx - ref.x) / _d * _v;
        ref.y += (_ty - ref.y) / _d * _v;
        if (abs(_tx - ref.x) > 12) ref.face = (_tx > ref.x) ? 1 : -1;
    };

    /// Snake _p loses the puck, which slides off at (_vx, _vy).
    static lose = function(_p, _vx, _vy, _no = 30)
    {
        _p.charge = 0;
        _p.no_t = max(_p.no_t, _no);
        if (puck.state != "snake" || puck.who != _p.pid) return;
        puck.state = "free";
        puck.vx = _vx;
        puck.vy = _vy;
        puck.vz = 1.4;
        puck.by = _p.pid;
        puck.free_t = 0;
    };

    static has_puck = function(_p) { return puck.state == "snake" && puck.who == _p.pid; };

    /// One step of snake _p.
    static move = function(_p)
    {
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;
        if (phase != "go") return;
        if (_p.dash_cd > 0) _p.dash_cd--;
        if (_p.no_t > 0) _p.no_t--;
        if (_p.swing_t > 0) _p.swing_t--;
        if (_p.shy_t > 0 && _p.hug_t <= 0) _p.shy_t--;
        if (_p.cold_t > 0) _p.cold_t--;
        if (_p.knock_t > 0 && --_p.knock_t == 0) _p.spin = 0;
        if (_p.knock_t > 0) _p.spin = (_p.spin + 17) mod 360;
        if (_p.ice_t > 0 && --_p.ice_t == 0)
        {
            spray(_p.x, _p.y, 24, make_colour_rgb(190, 236, 255), 4, 10);
            chime("glass");
            _p.cold_t = 90;
        }
        if (_p.hug_t > 0) _p.hug_t--;
        var _in = controls(_p), _free = _p.knock_t <= 0 && _p.hug_t <= 0 && _p.ice_t <= 0 && winner < 0 && (stop_t <= 0 || (stop_t > 110 && scorer == _p.pid));
        var _ix = _free ? _in.right - _in.left : 0, _iy = _free ? _in.down - _in.up : 0, _laden = has_puck(_p);
        if (_p.hug_t > 0) { _p.vx = 0; _p.vy = 0; }
        else if (_ix != 0 || _iy != 0)
        {
            var _to = darctan2(_iy, _ix), _v = _laden ? HOCKEY_LADEN : HOCKEY_SPEED;
            if (_p.charge > 0) _v = HOCKEY_AIMING;
            _p.h += clamp(angle_difference(_to, _p.h), -9, 9);
            if (_p.dash_t <= 0) { _p.vx = lerp(_p.vx, dcos(_to) * _v, 0.085); _p.vy = lerp(_p.vy, dsin(_to) * _v, 0.085); }
        }
        else { var _slow = (_p.knock_t > 0 || _p.ice_t > 0) ? 0.985 : 0.965; _p.vx *= _slow; _p.vy *= _slow; }
        if (_p.dash_t > 0) { _p.dash_t--; if (t mod 2 == 0) spray(_p.x, _p.y, 2, c_white, 2); }
        if (_free && stop_t <= 0 && _in.dash && _p.dash_cd <= 0 && _p.charge <= 0)
        {
            _p.dash_t = HOCKEY_DASH_T;
            _p.dash_cd = HOCKEY_DASH_CD;
            _p.vx = dcos(_p.h) * HOCKEY_DASH;
            _p.vy = dsin(_p.h) * HOCKEY_DASH;
            chime("scrape");
            spray(_p.x, _p.y, 10, c_white, 3);
        }
        _p.x += _p.vx;
        _p.y += _p.vy;
        var _hit = keep_in(_p, 17, 0.35);
        if (_hit > 3) { spray(_p.x, _p.y, 8, c_white, 2.4); sound("bonk"); if (_hit > 6) shake = max(shake, 5); }
        off_goals(_p, 15);
        for (var _i = 0; _i < 2; _i++)
        {
            // (Round the goalkeepers.)
            var _g = keepers[_i], _d = max(1, point_distance(_g.x, _g.y, _p.x, _p.y));
            if (_d < 27) { _p.x += (_p.x - _g.x) / _d * (27 - _d); _p.y += (_p.y - _g.y) / _d * (27 - _d); }
        }
        for (var _i = 0; _i < array_length(walls); _i++)
        {
            var _w = walls[_i];
            if (abs(_p.y - _w.y) > HOCKEY_WALL + 8 || abs(_p.x - _w.x) > 22) continue;
            _p.x = _w.x + ((_p.x < _w.x) ? -22 : 22);
            _p.vx *= -0.3;
        }
        _p.pace = point_distance(0, 0, _p.vx, _p.vy);
        _p.dist += _p.pace;
        if (abs(dcos(_p.h)) > 0.2) _p.face = (dcos(_p.h) > 0) ? 1 : -1;
        // Its skates scratch the ice.
        if (_p.pace > 2 && t mod 5 == 0)
        {
            var _a = at(_p.old_x, _p.old_y), _b = at(_p.x, _p.y);
            if (array_length(marks) < 150 && point_distance(_a[0], _a[1], _b[0], _b[1]) < 60) array_push(marks, { x1: _a[0], y1: _a[1] + 14 * _a[2], x2: _b[0], y2: _b[1] + 14 * _b[2], life: 420 });
        }
        if (t mod 5 == 0) { _p.old_x = _p.x; _p.old_y = _p.y; }
        if (!_free || stop_t > 0) { _p.charge = 0; return; }
        _p.aim = aim(_p, _iy);
        if (_laden)
        {
            if (_in.tongue || (_p.charge > 0 && _in.tongue_held)) _p.charge++;
            else if (_p.charge > 0) shoot(_p, _p.charge);
        }
        else
        {
            _p.charge = 0;
            if (_in.tongue && _p.swing_t <= 0) swing(_p);
        }
    };

    /// Which way snake _p shoots: into the rival's goal if it about looks there (_iy: Up or Down, for the corner), else straight ahead.
    static aim = function(_p, _iy)
    {
        var _gx = (1 - _p.pid * 2) * HOCKEY_GOAL, _b = blade(_p), _way = darctan2(-_b[1], _gx - _b[0]);
        if (abs(angle_difference(_way, _p.h)) > 62 || (_gx - _b[0]) * (1 - _p.pid * 2) < 8) return _p.h;
        var _side = HOCKEY_MOUTH - 13, _to = (_iy != 0) ? _iy * _side : clamp(_b[1] + dtan(clamp(angle_difference(_p.h, (_p.pid == 0) ? 0 : 180), -60, 60)) * (_gx - _b[0]), -_side, _side);
        return darctan2(_to - _b[1], _gx - _b[0]);
    };

    static shoot = function(_p, _charge)
    {
        var _q = min(1, _charge / HOCKEY_CHARGE), _a = _p.aim + random_range(-3, 3) * (1.2 - _q) + random_range(-2, 2) * max(0, _q * 2 - 1), _v = lerp(HOCKEY_SOFT, HOCKEY_HARD, _q);
        puck.state = "free";
        puck.vx = dcos(_a) * _v;
        puck.vy = dsin(_a) * _v;
        puck.vz = 0.8 + _q * 1.4;
        puck.lob = 0;
        // Some at the goal fly too high: right onto the bar, or over it. (So that it's about at its highest there.)
        var _k = 1 - _p.pid * 2, _far = HOCKEY_GOAL - puck.x * _k;
        if (_far > 50 && puck.vx * _k > 1 && abs(puck.y + puck.vy * _far / abs(puck.vx)) < HOCKEY_MOUTH && random(1) < HOCKEY_LOB)
        {
            var _z = choose(HOCKEY_HIGH, random_range(HOCKEY_HIGH + 26, HOCKEY_HIGH + 46)), _n = ln(1 - min(0.9, _far * 0.005 / abs(puck.vx))) / ln(0.995);
            puck.lob = max(0.17, 2 * _z / (_n * _n));
            puck.vz = _z / _n + puck.lob * (_n - 1) / 2;
        }
        puck.by = _p.pid;
        puck.free_t = 0;
        puck.shot = ++crack;
        _p.shots++;
        _p.charge = 0;
        _p.no_t = 16;
        _p.swing_t = 14;
        sound((_q > 0.6) ? "rebound" : "throw_");
        if (_q > 0.6) { shake = max(shake, 4); chime("whizz"); }
        spray(puck.x, puck.y, 6 + 10 * _q, c_white, 2 + _q * 2);
    };

    /// The stick without the puck: hits it if it's there, or off the other snake's stick.
    static swing = function(_p)
    {
        _p.swing_t = 14;
        sound("throw_");
        var _o = snakes[1 - _p.pid], _b = blade(_p), _d = min(point_distance(_p.x, _p.y, puck.x, puck.y), point_distance(_b[0], _b[1], puck.x, puck.y) + 6);
        if (_d > 48 || puck.z > 40) return;
        if (puck.state == "free") { puck.x = _b[0]; puck.y = _b[1]; shoot(_p, 14); return; }
        if (has_puck(_o))
        {
            lose(_o, dcos(_p.h) * 5 + random_range(-1, 1), dsin(_p.h) * 5 + random_range(-1, 1), 34);
            _p.no_t = 6;
            tell(_o, "HEY!", make_colour_rgb(255, 170, 120), 40);
            chime("scrape");
            sound("bonk");
        }
        else if (puck.state == "bumble") { var _m = bumbles[puck.who]; _m.state = "home"; _m.cd = 260; drop_puck(dcos(_p.h) * 4, dsin(_p.h) * 4); sound("bonk"); }
    };

    static drop_puck = function(_vx, _vy)
    {
        puck.state = "free";
        puck.vx = _vx;
        puck.vy = _vy;
        puck.vz = 1.2;
        puck.free_t = 0;
    };

    /// The two snakes meet: they push each other off, and a dash knocks the other one over.
    static meet = function()
    {
        var _a = snakes[0], _b = snakes[1], _d = max(1, point_distance(_a.x, _a.y, _b.x, _b.y));
        if (_d >= 34 || winner >= 0 || stop_t > 0) return;
        var _nx = (_b.x - _a.x) / _d, _ny = (_b.y - _a.y) / _d, _push = (34 - _d) / 2;
        if (_a.hug_t <= 0) { _a.x -= _nx * _push; _a.y -= _ny * _push; }
        if (_b.hug_t <= 0) { _b.x += _nx * _push; _b.y += _ny * _push; }
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _o = snakes[1 - _i], _s = (_i == 0) ? 1 : -1;
            if (_p.dash_t <= 0 || _o.knock_t > 0 || _o.hug_t > 0) continue;
            lose(_o, _nx * _s * 4 + random_range(-2, 2), _ny * _s * 4 + random_range(-2, 2), 45);
            _o.vx = _nx * _s * 6.4;
            _o.vy = _ny * _s * 6.4;
            _o.knock_t = 42;
            _o.falls++;
            _p.vx *= 0.35;
            _p.vy *= 0.35;
            _p.dash_t = 0;
            tell(_p, "BONK!", make_colour_rgb(255, 230, 120), 45);
            spray((_a.x + _b.x) / 2, (_a.y + _b.y) / 2, 18, c_white, 4, 10);
            shake = max(shake, 7);
            sound("bonk");
        }
        var _v = (_a.vx - _b.vx) * _nx + (_a.vy - _b.vy) * _ny;
        if (_v <= 0) return;
        _a.vx -= _nx * _v * 0.55;
        _a.vy -= _ny * _v * 0.55;
        _b.vx += _nx * _v * 0.55;
        _b.vy += _ny * _v * 0.55;
    };

    // ---------- The puck ----------

    static move_puck = function()
    {
        var _u = puck;
        _u.turn = (_u.turn + _u.spin + 720) mod 360;
        if (_u.state != "free") _u.lob = 0;
        if (_u.state == "snake")
        {
            var _p = snakes[_u.who], _b = blade(_p), _wag = (_p.charge > 0) ? 0 : dsin(t * 11) * 7, _ox = _u.x, _oy = _u.y;
            _u.spin = 0;
            _u.x = lerp(_u.x, _b[0] - dsin(_p.h) * _wag, 0.55);
            _u.y = lerp(_u.y, _b[1] + dcos(_p.h) * _wag, 0.55);
            _u.z = 0;
            _u.vx = _u.x - _ox;
            _u.vy = _u.y - _oy;
            var _f = fence(_u.x, _u.y, 9);
            if (_f.d > 0) { _u.x -= _f.nx * _f.d; _u.y -= _f.ny * _f.d; }
            if (crossed(_ox, _oy)) return;
            // (Not through the net, from behind or from the side: it stays outside.)
            if (netted(_u.x, _u.y)) { _u.x = _ox; _u.y = _oy; if (netted(_ox, _oy)) off_goals(_u, 9); }
            // (A goalkeeper pokes at it.)
            for (var _i = 0; _i < 2; _i++) { var _g = keepers[_i]; if (_g.pid != _p.pid && point_distance(_g.x, _g.y, _u.x, _u.y) < 30 && _g.save_t <= 0) { save(_g, true); _p.no_t = 40; _p.charge = 0; return; } }
            return;
        }
        if (_u.state == "bumble") { var _m = bumbles[_u.who]; _u.x = _m.x; _u.y = _m.y + 1; _u.z = HOCKEY_SMALL * 178; _u.spin = 6; return; }
        if (_u.state == "keeper")
        {
            var _g = keepers[_u.who];
            _u.x = _g.x - _g.k * 20;
            _u.y = _g.y + 3;
            _u.z = 0;
            _u.spin = 0;
            if (--_g.hold_t > 0) return;
            // Out to his own snake, if the way is free.
            var _o = snakes[_g.pid], _a = darctan2(_o.y + _o.vy * 20 - _u.y, _o.x + _o.vx * 20 - _u.x);
            if (abs(angle_difference(_a, (_g.k < 0) ? 0 : 180)) > 70) _a = ((_g.k < 0) ? 0 : 180) + random_range(-50, 50);
            drop_puck(dcos(_a) * 8.5, dsin(_a) * 8.5);
            _u.by = _g.pid;
            _g.save_t = 16;
            _g.slack = 40;
            sound("throw_");
            return;
        }
        if (_u.state == "net")
        {
            // It flies into the net, which gives way, swings back, and keeps it.
            var _k = sign(_u.x), _side = (_u.y < 0) ? -1 : 1, _back = abs(_u.x) - HOCKEY_GOAL - HOCKEY_DEEP + 4, _out = abs(_u.y) - HOCKEY_MOUTH + 8;
            _u.free_t++;
            _u.spin *= 0.9;
            if (_back > 0) _u.vx -= _k * _back * 0.14;
            if (_out > 0) _u.vy -= _side * _out * 0.14;
            _u.vx *= (_u.vx * _k < 0) ? 0.6 : 0.93;
            _u.vy *= (_out > 0 && _u.vy * _side < 0) ? 0.6 : 0.93;
            _u.x += _u.vx;
            _u.y += _u.vy;
            _u.z = max(0, _u.z - 1.5);
            return;
        }
        if (_u.state != "free") return;
        _u.free_t++;
        var _v = point_distance(0, 0, _u.vx, _u.vy), _n = max(1, ceil(_v / 5));
        _u.spin = clamp(_v * 2.4, 0, 26);
        for (var _i = 0; _i < _n; _i++)
        {
            var _ox = _u.x, _oy = _u.y;
            _u.x += _u.vx / _n;
            _u.y += _u.vy / _n;
            if (stop_t <= 0 && winner < 0)
            {
                for (var _j = 0; _j < 2; _j++) if (stopped(keepers[_j])) return;
                for (var _j = 0; _j < array_length(walls); _j++)
                {
                    var _w = walls[_j];
                    if (_w.age < 4 || _u.z > 60 || abs(_u.y - _w.y) > HOCKEY_WALL + 6 || (_ox - _w.x) * (_u.x - _w.x) > 0 && abs(_u.x - _w.x) > 9) continue;
                    _u.x = _w.x + ((_ox < _w.x) ? -10 : 10);
                    _u.vx *= -0.6;
                    spray(_w.x, _u.y, 14, make_colour_rgb(190, 236, 255), 3, 12);
                    chime("glass");
                    if (_w.age < HOCKEY_WALL_T - 16) _w.age = HOCKEY_WALL_T - 16;
                    var _g = keepers[_w.k];
                    if (_u.shot != _g.block) { _g.block = _u.shot; _g.saves++; cheer[snakes[_w.k].who] = max(cheer[snakes[_w.k].who], 50); }
                    break;
                }
            }
            if (crossed(_ox, _oy)) return;
            if (keep_in(_u, 9, (_u.z > 40) ? 0.3 : 0.75) > 2.5) { sound("rebound"); spray(_u.x, _u.y, 5, c_white, 2); }
        }
        _u.z += _u.vz;
        _u.vz -= max(0.17, _u.lob);
        if (netted(_u.x, _u.y))
        {
            // (Over the bar, and down on the net: it slides off behind.)
            var _top = net_top(abs(_u.x) - HOCKEY_GOAL);
            if (_u.z <= _top) { _u.z = _top; _u.vz = 0; _u.vx += sign(_u.x) * 0.4; }
        }
        if (_u.z <= 0) { _u.z = 0; _u.lob = 0; _u.vz = (_u.vz < -1.4) ? -_u.vz * 0.35 : 0; }
        var _slow = (_u.z > 0) ? 0.995 : 0.985;
        _u.vx *= _slow;
        _u.vy *= _slow;
        if (winner >= 0 || stop_t > 0) return;
        // Whoever has a stick there takes it: the nearer one.
        var _best = undefined, _near = infinity;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i];
            if (_p.no_t > 0 || _p.knock_t > 0 || _p.hug_t > 0 || _p.ice_t > 0 || _u.z > 30) continue;
            var _b = blade(_p), _d = min(point_distance(_b[0], _b[1], _u.x, _u.y), point_distance(_p.x, _p.y, _u.x, _u.y) - 4);
            if (_d < 23 && _d < _near) { _best = _p; _near = _d; }
        }
        if (_best == undefined) return;
        _u.state = "snake";
        _u.who = _best.pid;
        _u.by = _best.pid;
        chime("scrape");
    };

    /// True if (_x, _y) is in a goal, or in its net.
    static netted = function(_x, _y) { return abs(_x) > HOCKEY_GOAL && abs(_x) < HOCKEY_GOAL + HOCKEY_DEEP + 8 && abs(_y) < HOCKEY_MOUTH + 8; };

    /// How high the net is, _in behind the goal line.
    static net_top = function(_in)
    {
        var _q = clamp(_in / HOCKEY_DEEP, 0, 1);
        return HOCKEY_HIGH * ((_q <= 0.6) ? lerp(1, 0.85, _q / 0.6) : lerp(0.85, 0, (_q - 0.6) / 0.4));
    };

    /// The puck went from (_ox, _oy) to where it is: into a goal, or off its posts, its bar, its sides or its back? True if it's a goal.
    static crossed = function(_ox, _oy)
    {
        var _u = puck;
        for (var _k = -1; _k <= 1; _k += 2)
        {
            var _a = _ox * _k - HOCKEY_GOAL, _b = _u.x * _k - HOCKEY_GOAL;
            if (_a <= 0 && _b > 0)
            {
                var _y = lerp(_oy, _u.y, _a / (_a - _b));
                if (abs(_y) < HOCKEY_MOUTH - 5 && _u.z < HOCKEY_HIGH - 8) { if (stop_t <= 0 && winner < 0) { goal(_k); return true; } }
                else if (abs(_y) < HOCKEY_MOUTH + 9 && _u.state == "free")
                {
                    if (_u.z > HOCKEY_HIGH + 9) { _u.lob = max(_u.lob, 0.5); return false; }        // (over it)
                    // The post, or the bar!
                    _u.x = _ox;
                    _u.y = _oy;
                    if (abs(_y) < HOCKEY_MOUTH - 5) { _u.vx *= -0.4; _u.vz = random_range(0.5, 2.5); _u.lob = 0.35; }
                    else { _u.vx *= -0.65; _u.vy += ((_y < 0) ? -1 : 1) * random_range(0.6, 2.4); }
                    chime("bell");
                    spray(_u.x, _u.y, 10, make_colour_rgb(255, 230, 120), 3, 12);
                    return false;
                }
            }
            else if (_b > 0 && _b < HOCKEY_DEEP + 8 && abs(_u.y) < HOCKEY_MOUTH + 8 && _u.z < max(net_top(_b), HOCKEY_HIGH * 0.6) && (_a >= HOCKEY_DEEP + 8 || abs(_oy) >= HOCKEY_MOUTH + 8))
            {
                if (_a >= HOCKEY_DEEP + 8) { _u.vx *= -0.5; _u.x = _k * (HOCKEY_GOAL + HOCKEY_DEEP + 9); }
                else { _u.vy *= -0.5; _u.y = ((_oy < 0) ? -1 : 1) * (HOCKEY_MOUTH + 9); }
            }
        }
        return false;
    };

    /// A goal, in the goal on side _k.
    static goal = function(_k)
    {
        puck.state = "net";
        puck.vx = _k * clamp(abs(puck.vx), 5, 9);
        puck.vy = clamp(puck.vy, -5, 5);
        puck.free_t = 0;
        if (!decides) return;
        var _i = (_k > 0) ? 0 : 1, _p = snakes[_i], _o = snakes[1 - _i];
        _p.goals++;
        scorer = _i;
        cheer[_p.who] = 170;
        shake = max(shake, 12);
        sound("gem");
        chime("bell");
        for (var _n = 0; _n < 3; _n++) spray(puck.x, puck.y + (_n - 1) * 20, 16, make_colour_hsv(irandom(255), 170, 255), 5, 20);
        tell(_p, (puck.by == _i) ? choose("GOOOAL!", "SSSCORE!", "HISS-TORIC!") : "THANK YOU!", make_colour_rgb(255, 230, 120), 100);
        tell(_o, (puck.by == 1 - _i) ? "OOPS! OWN GOAL!" : "NOOO!", make_colour_rgb(255, 170, 120), 80);
        for (var _n = 0; _n < 2; _n++) { snakes[_n].charge = 0; snakes[_n].swing_t = 0; }
        if (_p.goals >= HOCKEY_WIN) { finish(_i); return; }
        stop_t = 230;
    };

    static finish = function(_who)
    {
        winner = _who;
        end_t = 0;
        for (var _i = 0; _i < 2; _i++) { snakes[_i].charge = 0; snakes[_i].dash_t = 0; }
        cheer_all(400);
        chime("bell");
        sound("boss_win");
        ref.up = 200;
    };

    static step_end = function()
    {
        end_t++;
        if (end_t mod 16 == 1)
        {
            var _x = random_range(60, 900), _y = random_range(30, 130), _hue = irandom(255);
            puff(_x, _y, 26, make_colour_hsv(_hue, 170, 255), 5);
            puff(_x, _y, 12, make_colour_hsv((_hue + 90) mod 256, 110, 255), 3);
            if (end_t mod 32 == 1) chime("boom");
        }
        if (end_t < 220) return;
        phase = "over";         // (no medal: it isn't one of the Hiss-mas Games)
    };

    // ---------- The goalkeepers ----------

    static move_keeper = function(_g)
    {
        var _u = puck, _k = _g.k, _rival = snakes[1 - _g.pid];
        if (_g.cast_t > 0) _g.cast_t--;
        if (_g.save_t > 0) _g.save_t--;
        if (_g.wall_cd > 0) _g.wall_cd--;
        if (_g.freeze_cd > 0) _g.freeze_cd--;
        if (_g.slack > 0) _g.slack--;
        if (stop_t > 0 || winner >= 0) { _g.chill_t = 0; return; }
        // He follows the puck, or where a shot will come.
        var _far = HOCKEY_GOAL - _u.x * _k, _to = clamp(_u.y * 0.4, -HOCKEY_MOUTH + 16, HOCKEY_MOUTH - 16), _comes = _u.state == "free" && _u.vx * _k > 3 && _far > 0;
        if (_comes)
        {
            var _at = _u.y + _u.vy * (_far - 24) / abs(_u.vx);
            // (Not quite the right place: it's another one for each shot.)
            if (abs(_at) < HOCKEY_MOUTH + 20) _to = clamp(_at + 28 * dsin(_u.shot * 97), -HOCKEY_MOUTH + 12, HOCKEY_MOUTH - 12);
            // A wall of frost, sometimes: more often for a shot at the middle. (Nearer to him, if the shot comes from near.)
            if (_g.seen != _u.shot && _u.shot > 0 && _u.by != _g.pid)
            {
                _g.seen = _u.shot;
                var _run = abs(_u.vx) * 5, _wx = clamp(_far - _run, 50, HOCKEY_WALL_X);
                if (_g.wall_cd <= 0 && _u.lob <= 0 && _far - _wx >= _run - 1 && abs(_at) < HOCKEY_MOUTH + 6 && random(1) < lerp(HOCKEY_WALL_MID, HOCKEY_WALL_POST, min(1, abs(_at) / (HOCKEY_MOUTH - 13))))
                {
                    _g.wall_cd = HOCKEY_WALL_CD;
                    _g.cast_t = 34;
                    array_push(walls, { x: _k * (HOCKEY_GOAL - _wx), y: _u.y + _u.vy * (_far - _wx) / abs(_u.vx), age: 0, k: _g.pid });
                    chime("magic");
                }
            }
        }
        // (A puck that lies about in his crease he fetches.)
        var _lies = _u.state == "free" && point_distance(_u.x, _u.y, _k * HOCKEY_GOAL, 0) < HOCKEY_CREASE && _u.x * _k < HOCKEY_GOAL && point_distance(0, 0, _u.vx, _u.vy) < 3;
        if (_lies) _to = clamp(_u.y, -HOCKEY_MOUTH, HOCKEY_MOUTH);
        if (_g.cast_t <= 0 && _u.state != "keeper") _g.y = approach(_g.y, _to, HOCKEY_KEEP_V);
        if (_lies && _g.slack <= 0 && (point_distance(_u.x, _u.y, _g.x, _g.y) < 40 || _u.free_t > 100)) { hold(_g); return; }
        // The rival is in his crease: he freezes it.
        var _inside = point_distance(_rival.x, _rival.y, _k * HOCKEY_GOAL, 0) < HOCKEY_CREASE + 4 && _rival.x * _k < HOCKEY_GOAL;
        _g.in_t = _inside ? _g.in_t + 1 : 0;
        if (_g.chill_t <= 0)
        {
            if (_g.in_t < 26 || _g.freeze_cd > 0 || _rival.ice_t > 0) return;
            _g.chill_t = 34;
            _g.cast_t = 44;
            _g.freeze_cd = HOCKEY_FREEZE_CD;
            chime("got_storm");
            return;
        }
        if (--_g.chill_t > 0) return;
        shake = max(shake, 5);
        chime("glass");
        for (var _n = 0; _n < 9; _n++) { var _a = random(360), _r = random(HOCKEY_CREASE); spray(_k * HOCKEY_GOAL - _k * abs(dcos(_a)) * _r, dsin(_a) * _r, 4, make_colour_rgb(190, 236, 255), 3, 4); }
        if (_u.state == "free" && point_distance(_u.x, _u.y, _k * HOCKEY_GOAL, 0) < HOCKEY_CREASE) { _u.vx *= 0.1; _u.vy *= 0.1; }
        if (!_inside || _rival.hug_t > 0) return;
        lose(_rival, 0, 0, 40);
        _rival.ice_t = HOCKEY_FREEZE;
        _rival.vx *= 0.3;
        _rival.vy *= 0.3;
        _rival.dash_t = 0;
        tell(_rival, "BRRR!", make_colour_rgb(170, 230, 255), 60);
    };

    /// Does goalkeeper _g stop the puck, which is on its way? A slow one always; of the others some get past him, most of all between his feet.
    static stopped = function(_g)
    {
        var _u = puck, _in = HOCKEY_GOAL - _u.x * _g.k;
        if (_g.slack > 0 || _u.vx * _g.k <= 0 || _in < 6 || _in > 36 || _u.z > 45 || abs(_u.y - _g.y) > HOCKEY_KEEP) return false;
        var _v = point_distance(0, 0, _u.vx, _u.vy);
        if (_v > 6.5)
        {
            var _feet = abs(_u.y + _u.vy * (_in - 24) / abs(_u.vx) - _g.y) < HOCKEY_FEET, _hard = clamp((_v - 10.5) / 1.5, 0, 1);
            var _stops = _feet ? lerp(HOCKEY_FEET_HALF, HOCKEY_FEET_FULL, _hard) : lerp(HOCKEY_STOP_HALF, HOCKEY_STOP_FULL, _hard);
            if (random(1) < lerp(1, _stops, clamp((_v - 7) / 1.5, 0, 1))) { save(_g, false); return false; }
            // (Past him: he reaches for it, or it's through between his feet.)
            _g.slack = 14;
            if (!_feet) _g.save_t = 24;
            return false;
        }
        hold(_g);
        return true;
    };

    /// He hits the puck away: a shot, or (_poke) off a snake's stick.
    static save = function(_g, _poke)
    {
        var _side = (puck.y == _g.y) ? choose(-1, 1) : sign(puck.y - _g.y);
        puck.state = "free";
        puck.vx = -_g.k * random_range(3.4, 6);
        puck.vy = _side * random_range(1.5, 5);
        puck.vz = 1.6;
        puck.free_t = 0;
        _g.save_t = 24;
        _g.slack = 14;
        if (_poke) chime("scrape");
        else
        {
            _g.saves++;
            cheer[snakes[_g.pid].who] = max(cheer[snakes[_g.pid].who], 60);
            shake = max(shake, 5);
        }
        sound("bonk");
        spray(puck.x, puck.y, 12, make_colour_rgb(190, 236, 255), 3, 8);
    };

    /// He has the puck, for a moment.
    static hold = function(_g)
    {
        puck.state = "keeper";
        puck.who = _g.pid;
        puck.vx = 0;
        puck.vy = 0;
        _g.hold_t = 45;
        _g.save_t = 20;
        sound("pop");
    };

    // ---------- The Bumbles ----------

    /// Four of them, two in each half, the one half like the other.
    static place_bumbles = function(_shown)
    {
        bumbles = [];
        for (var _n = 0; _n < 2; _n++)
        {
            var _x = random_range(115, 215) * size, _y = ((_n == 0) ? random_range(-205, -130) : random_range(110, 190)) * size;
            for (var _k = -1; _k <= 1; _k += 2) array_push(bumbles,
            {
                x: _x * _k, y: _y, hx: _x * _k, hy: _y, h: 0, face: -_k, state: "idle", t: 0, cd: 0, p: 0, odd: irandom(359), show: _shown, no: array_length(bumbles), z: 0, roll: 0,
            });
        }
    };

    static move_bumble = function(_b)
    {
        if (_b.cd > 0) _b.cd--;
        _b.t++;
        var _u = puck, _v = 0, _tx = _b.hx, _ty = _b.hy;
        var _d = point_distance(_b.x, _b.y, _u.x, _u.y), _play = stop_t <= 0 && winner < 0;
        switch (_b.state)
        {
            case "idle":
                if (!_play || _b.cd > 0) break;
                if (_u.state == "free" && _d < HOCKEY_NEAR && _u.free_t > 6 && point_distance(0, 0, _u.vx, _u.vy) < 9) { _b.state = "fetch"; _b.t = 0; chime("got_ball"); break; }
                for (var _i = 0; _i < 2; _i++)
                {
                    var _p = snakes[_i];
                    if (_p.shy_t > 0 || _p.hug_t > 0 || _p.ice_t > 0 || point_distance(_p.x, _p.y, _b.x, _b.y) > HOCKEY_NEAR) continue;
                    if (wooed(_i, _b)) continue;
                    _b.state = "chase";
                    _b.p = _i;
                    _b.t = 0;
                    chime("kiss");
                    break;
                }
                break;
            case "fetch":
                if (!_play || _u.state != "free" || _b.t > 100) { _b.state = "home"; _b.cd = 60; break; }
                _tx = _u.x;
                _ty = _u.y;
                _v = HOCKEY_BUMBLE;
                if (_d > 28 || _u.z > 60) break;
                _b.state = "carry";
                _b.t = -irandom_range(90, 160);
                _b.h = random(360);
                _u.state = "bumble";
                _u.who = _b.no;
                sound("pop");
                _b.say = choose("MINE!", "SHINY!", "YUMMY!", "WHEEE!");
                break;
            case "carry":
                if (_u.state != "bumble" || _u.who != _b.no) { _b.state = "home"; _b.cd = 200; break; }
                _b.h += dsin(t * 2.3 + _b.odd) * 3.4;
                if (abs(_b.x) > HOCKEY_GOAL - HOCKEY_CREASE - 40 || fence(_b.x, _b.y, 60).d > 0) _b.h += clamp(angle_difference(darctan2(-_b.y, -_b.x), _b.h), -7, 7);
                _tx = _b.x + dcos(_b.h) * 50;
                _ty = _b.y + dsin(_b.h) * 50;
                _v = HOCKEY_BUMBLE * 0.8;
                if (_b.t < 0) break;
                // Enough: he kicks it away, not at a goal.
                var _a = random(360);
                repeat (12) { if (abs(_b.y + dtan(clamp(_a, -80, 80)) * 100) > 0 && abs(dcos(_a)) < 0.8) break; _a = random(360); }
                drop_puck(dcos(_a) * 8, dsin(_a) * 8);
                _u.z = 20;
                _u.by = -1;
                _u.shot = 0;
                _b.state = "home";
                _b.cd = 330;
                sound("rebound");
                break;
            case "chase":
                var _p = snakes[_b.p];
                if (!_play || _b.t > 80 || _p.hug_t > 0 || _p.ice_t > 0 || point_distance(_b.x, _b.y, _b.hx, _b.hy) > 210) { _b.state = "home"; _b.cd = 90; break; }
                _tx = _p.x;
                _ty = _p.y;
                _v = HOCKEY_BUMBLE;
                if (point_distance(_b.x, _b.y, _p.x, _p.y) > 26) break;
                var _w = random(360);
                lose(_p, dcos(_w) * 4, dsin(_w) * 4, HOCKEY_HUG);
                _p.hug_t = HOCKEY_HUG;
                _p.shy_t = 300;
                _p.dash_t = 0;
                _p.knock_t = 0;
                _p.spin = 0;
                _b.state = "hug";
                _b.t = 0;
                _b.x = _p.x;
                _b.y = _p.y + 4;
                tell(_p, choose("NOT NOW!", "LET GO!", "SO... FLUFFY!", "MMMPF!"), make_colour_rgb(255, 180, 210), 70);
                chime("kiss");
                break;
            case "hug":
                if (_b.t mod 12 == 0) spray(_b.x + random_range(-20, 20), _b.y, 2, make_colour_rgb(255, 110, 150), 1.6, 48);
                if (snakes[_b.p].hug_t <= 0) { _b.state = "home"; _b.cd = 330; }
                break;
            case "home":
                _v = 3;
                if (point_distance(_b.x, _b.y, _tx, _ty) < 4) { _b.state = "idle"; _v = 0; }
                break;
        }
        if (_v <= 0) return;
        var _far = max(0.01, point_distance(_b.x, _b.y, _tx, _ty));
        _v = min(_v, _far);
        var _o = { x: _b.x + (_tx - _b.x) / _far * _v, y: _b.y + (_ty - _b.y) / _far * _v, vx: 0, vy: 0 };
        keep_in(_o, 20, 0);
        off_goals(_o, 17);
        _b.x = _o.x;
        _b.y = _o.y;
        if (abs(_tx - _b.x) > 6) _b.face = (_tx > _b.x) ? 1 : -1;
        if (t mod 9 == 0) spray(_b.x, _b.y, 1, c_white, 1.4);
    };

    /// True if another Bumble than _b is after snake _i already.
    static wooed = function(_i, _b)
    {
        for (var _n = 0; _n < array_length(bumbles); _n++) if (bumbles[_n] != _b && bumbles[_n].p == _i && (bumbles[_n].state == "chase" || bumbles[_n].state == "hug")) return true;
        return false;
    };

    // ---------- The intro ----------

    /// How far step t is through from _a to _b: 0 to 1.
    static part = function(_a, _b) { return clamp((t - _a) / (_b - _a), 0, 1); };

    static move_intro = function()
    {
        for (var _i = 0; _i < 2; _i++) if (t > 15 && controls(snakes[_i]).skip) { skip_intro(); return; }
        fair.turn = (fair.turn + fair.spin) mod 360;
        for (var _i = 0; _i < 2; _i++) { var _p = snakes[_i]; if (_p.note_t > 0) _p.note_t--; if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8; }
        // The camera goes nearer to the carousel, and back out as the new rink is there.
        var _near = part(300, 400) - part(470, 640);
        zoom = 1 + 0.16 * (_near * _near * (3 - 2 * _near));
        // The crowd comes.
        if (t == 60) chime("jingle");
        if (t > 70 && t < 330 && t mod 34 == 0) sound("select");
        if (t == 300) { cheer_all(120); chime("bell"); }
        // The balloons lift the carousel off.
        if (t == 330) chime("magic");
        if (t >= 330) fair.spin = min(7, fair.spin + 0.06);
        if (t == 372) { chime("whizz"); shake = 10; }
        lift = power(part(372, 480), 2.2) * 520;
        // The ice machine lays the new ice.
        if (t == 440) chime("got_storm");
        wipe = lerp(-90, 1060, part(440, 640));
        if (t > 440 && t < 640)
        {
            if (t mod 18 == 0) chime("scrape");
            repeat (4) puff(wipe + random_range(-14, 14), random_range(200, 500), 2, c_white, 5);
        }
        // The goals come down.
        for (var _i = 0; _i < 2; _i++)
        {
            var _on = 650 + _i * 40, _q = part(_on, _on + 34);
            drop[_i] = 420 * (1 - _q * _q);
            if (t > _on + 34) drop[_i] = abs(dsin((t - _on - 34) * 9)) * max(0, 20 - (t - _on - 34)) * 0.7;
            if (t != _on + 34) continue;
            shake = 12;
            sound("bonk");
            chime("boom");
            for (var _n = -1; _n <= 1; _n++) spray((_i * 2 - 1) * HOCKEY_GOAL, _n * 50, 12, c_white, 4);
        }
        // The goalkeepers, out of a whirl of snow.
        if (t == 750) { chime("storm"); }
        for (var _i = 0; _i < 2; _i++)
        {
            var _g = keepers[_i], _on = 750 + _i * 30;
            _g.show = part(_on + 24, _on + 50);
            if (_g.cast_t > 0) _g.cast_t--;
            if (t > _on && t < _on + 50) { var _a = t * 25; spray(_g.x + dcos(_a) * 34, _g.y + dsin(_a) * 20, 3, make_colour_rgb(190, 236, 255), 2, (t - _on) * 2); }
            if (t == _on + 40) { _g.cast_t = 60; shake = 6; chime("howl"); }
        }
        // The Bumbles tumble in through the gate.
        if (t == 845) { place_bumbles(false); chime("got_ball"); }
        for (var _i = 0; _i < array_length(bumbles); _i++)
        {
            var _b = bumbles[_i], _on = 850 + _i * 16, _q = part(_on, _on + 62);
            _b.show = t >= _on;
            _b.x = lerp(-118 * size, _b.hx, _q);
            _b.y = lerp(-HOCKEY_Y + 8, _b.hy, _q);
            _b.face = (_b.hx > -118 * size) ? 1 : -1;
            _b.state = (_q < 1) ? "home" : "idle";
            _b.z = (_q > 0 && _q < 1) ? abs(dsin(_q * 540)) * 30 : 0;
            _b.roll = (_q < 0.66) ? -_q / 0.66 * 720 * _b.face : 0;
            if (t == _on + 62) { spray(_b.x, _b.y, 12, c_white, 3); sound("pop"); if (_b.hx > 0) _b.face = -1; }
        }
        // The snakes, and their gear.
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _k = _i * 2 - 1, _on = 960 + _i * 14, _q = part(_on, _on + 76), _ox = _p.x, _oy = _p.y;
            if (t < _on) { _p.x = -118 * size; _p.y = -HOCKEY_Y - 40; for (var _n = 0; _n < 5; _n++) _p.segs[_n] = [_p.x, _p.y - _n, 0]; continue; }
            // (Out of the gate, and round to its place.)
            _p.x = lerp(lerp(-118 * size, _k * 210, _q), lerp(_k * 210, _k * 84, _q), _q);
            _p.y = lerp(lerp(-HOCKEY_Y + 2, -40, _q), lerp(-40, 0, _q), _q);
            var _v = point_distance(_ox, _oy, _p.x, _p.y);
            _p.pace = _v;
            if (_q < 1 && _v > 0.3 && t > _on + 1) _p.h = darctan2(_p.y - _oy, _p.x - _ox);
            if (_q >= 1) { _p.h += clamp(angle_difference((_i == 0) ? 0 : 180, _p.h), -12, 12); _p.pace = 0; }
            if (abs(dcos(_p.h)) > 0.2) _p.face = (dcos(_p.h) > 0) ? 1 : -1;
            body(_p);
            _p.helmet_z = 300 * (1 - part(1050, 1076));
            _p.stick_z = 300 * (1 - part(1080, 1106));
            if (t == 1076) { _p.hat = false; sound("bonk"); spray(_p.x, _p.y, 10, c_white, 3, 24); tell(_p, "OOF!", c_white, 26); }
            if (t == 1106) { sound("gulp"); tell(_p, "GOT IT!", obj_game.xmas.snakes[_p.who].colour, 40); cheer[_p.who] = 60; }
        }
        // The referee, with the puck.
        if (t == 1120) { ref.on = true; ref.face = 1; chime("jingle"); }
        if (ref.on)
        {
            var _q = part(1120, 1196);
            ref.x = lerp(-118 * size, 0, _q);
            ref.y = lerp(-HOCKEY_Y + 6, -16, _q);
            if (t == 1200) { ref.up = 40; sound("flag"); cheer_all(90); }
        }
        move_ref();
        move_bits();
        if (t >= HOCKEY_INTRO) begin_ready();
    };

    /// Everything where it is at the end of the intro.
    static skip_intro = function()
    {
        for (var _i = 0; _i < 2; _i++) { snakes[_i].note_t = 0; snakes[_i].hat = false; }
        bits = [];
        place_bumbles(true);
        sound("select");
        begin_ready();
    };

    static begin_ready = function()
    {
        phase = "ready";
        t = 0;
        zoom = 1;
        lift = 600;
        wipe = 1000;
        drop = [0, 0];
        shake = 0;
        for (var _i = 0; _i < 2; _i++) { snakes[_i].hat = false; snakes[_i].helmet_z = 0; snakes[_i].stick_z = 0; keepers[_i].show = 1; keepers[_i].cast_t = 0; }
        for (var _i = 0; _i < array_length(bumbles); _i++) { var _b = bumbles[_i]; _b.show = true; _b.x = _b.hx; _b.y = _b.hy; _b.z = 0; _b.roll = 0; _b.state = "idle"; }
        line_up();
        ref.on = true;
        ref.x = 0;
        ref.y = -16;
        ref.walk = false;
    };

    // ---------- Drawing ----------

    static draw = function()
    {
        var _m = matrix_get(matrix_world), _s = 640 / SKATE_W * zoom;
        var _ox = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0, _oy = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0;
        draw_clear(make_colour_rgb(28, 24, 76));
        // (Nearer, about the carousel.)
        matrix_set(matrix_world, matrix_multiply(matrix_build(_ox - 480 * _s + 320, _oy - 270 * _s + 180, 0, 0, 0, 0, _s, _s, 1), _m));
        var _old = wipe < 960, _new = wipe > 0, _cut = clamp(wipe, 0, 960) * 1.5;
        if (_old) draw_sprite_ext(spr_xmas_rink, 1, 0, 0, 2 / 3, 2 / 3, 0, c_white, 1);
        if (_new) draw_sprite_part_ext(spr_xmas_hockey, 0, 0, 0, _cut, 810, 0, 0, 2 / 3, 2 / 3, c_white, 1);
        draw_wheel(112, 124, 0.84);
        draw_sprite_ext(spr_xmas_bigtree, ((t div 30) mod 2 == 0) ? 1 : 0, rules.tree[0], 189, rules.tree[1], rules.tree[1], 0, c_white, 1);
        draw_crowd();
        draw_strings();
        if (phase != "intro") draw_door();
        draw_floor();

        var _all = [];
        if (_old) array_push(_all, { y: 0, f: draw_leaving, a: undefined });
        if (_new) for (var _i = 0; _i < 2; _i++)
        {
            if (drop[_i] > 400) continue;
            array_push(_all, { y: -HOCKEY_MOUTH - 2, f: draw_goal_far, a: _i });
            array_push(_all, { y: HOCKEY_MOUTH + 1, f: draw_goal_near, a: _i });
            if (keepers[_i].show > 0) array_push(_all, { y: keepers[_i].y, f: draw_keeper, a: keepers[_i] });
        }
        for (var _i = 0; _i < array_length(bumbles); _i++) if (bumbles[_i].show) array_push(_all, { y: bumbles[_i].y + ((bumbles[_i].state == "hug") ? 10 : 0), f: draw_bumble, a: bumbles[_i] });
        for (var _i = 0; _i < array_length(walls); _i++) for (var _n = -2; _n <= 2; _n++) array_push(_all, { y: walls[_i].y + _n * HOCKEY_WALL / 2.4, f: draw_wall, a: { w: walls[_i], n: _n } });
        if (phase != "intro" || t > 960) for (var _i = 0; _i < 2; _i++) if (snakes[_i].y > -HOCKEY_Y) array_push(_all, { y: snakes[_i].y, f: draw_player, a: snakes[_i] });
        if (ref.on || phase != "intro") array_push(_all, { y: ref.y, f: draw_ref, a: ref });
        if ((puck.state != "ref" || ref.on || phase != "intro") && puck.state != "bumble") array_push(_all, { y: puck.y, f: draw_puck, a: puck });
        array_sort(_all, function(_a, _b) { return sign(_a.y - _b.y); });
        for (var _i = 0; _i < array_length(_all); _i++) { var _f = _all[_i].f; _f(_all[_i].a); }
        if (_old) draw_sprite_ext(spr_xmas_rinkrail, 1, 0, 270, 2 / 3, 2 / 3, 0, c_white, 1);
        if (_new) draw_sprite_part_ext(spr_xmas_hockeyrail, 0, 0, 0, _cut, 405, 0, 270, 2 / 3, 2 / 3, c_white, 1);
        if (_old && _new) draw_laying();
        for (var _i = 0; _i < array_length(near); _i++) draw_fan(come(near[_i]), false);

        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_colour(c_white);
        draw_set_alpha(0.55);
        for (var _i = 0; _i < 60; _i++) draw_circle((_i * 71.9 + sin(t * 0.01 + _i) * 24 + SKATE_W) mod SKATE_W, (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod SKATE_H, 1 + (_i mod 3) * 0.6, false);
        draw_set_alpha(1);
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
        for (var _i = 0; _i < array_length(bumbles); _i++) { var _b = bumbles[_i]; if (_b.state == "carry" && _b.t < 0) { var _a = at(_b.x, _b.y, 128); hud_text(_a[0], _a[1], _b.say, 0.5, fa_center, make_colour_rgb(255, 236, 170)); } }
        matrix_set(matrix_world, _m);

        if (phase == "over") { draw_over(); return; }
        if (phase == "intro") { draw_captions(); if (paused) draw_paused(); return; }
        draw_board();
        if (paused) { draw_paused(); return; }
        if (phase == "ready") draw_rules();
        else if (winner >= 0) { if (end_t > 30) xmas_rainbow_text(320, 92, (winner == 2) ? "IT'S A DRAW!" : obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", 1.1); }
        else if (stop_t > 120) xmas_rainbow_text(320, 92, "GOAL!", 1.2);
    };

    /// The intro's words, and how to skip it.
    static draw_captions = function()
    {
        static _all =
        [
            [20, 150, "MEANWHILE, AT THE WINTER FAIR..."], [170, 320, "THE WHOLE TOWN IS COMING!"], [345, 470, "UP, UP AND AWAY!"], [500, 640, "MAKE WAY FOR THE NEW ICE!"],
            [775, 850, "IN GOAL: KRAMPUS... AND KRAMPUS!"], [870, 960, "THE BUMBLES! THEY LOVE HUGS!"], [985, 1110, "PETO AND SOCKEE!", "AND NOW... OH NO. IT'S ARI!"], [1125, 1240, "THE REFEREE HAS THE PUCK!"],
        ];
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _c = _all[_i];
            if (t < _c[0] || t > _c[1]) continue;
            var _q = min(1, (t - _c[0]) / 12, (_c[1] - t) / 12);
            draw_set_colour(make_colour_rgb(20, 10, 50));
            draw_set_alpha(0.6 * _q);
            draw_roundrect_ext(110, 312, 530, 340, 14, 14, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
            hud_text(320, 316, (array_length(_c) > 3 && xmas_cpu_on()) ? _c[3] : _c[2], 0.46, fa_center, make_colour_rgb(255, 236, 170), _q);
        }
        if (t > 15) body_text(632, 344, xmas_first_key((key_set(0) != "") ? key_set(0) : key_set(1), "jump") + ": skip", make_colour_rgb(200, 214, 255), fa_right);
    };

    /// Before the match: the keys, under 3, 2, 1.
    static draw_rules = function()
    {
        draw_set_colour(c_black);
        draw_set_alpha(0.6);
        draw_roundrect_ext(70, 100, 570, 262, 20, 20, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_ready();
        hud_text(320, 106, "HISS-MAS HOCKEY", 0.56, fa_center, make_colour_rgb(160, 255, 200));
        body_text(320, 128, "First to " + string(HOCKEY_WIN) + " goals, or the most after 3 minutes!", make_colour_rgb(255, 230, 120), fa_center);
        for (var _i = 0; _i < 2; _i++)
        {
            var _ks = key_set(_i), _x = 200 + _i * 240, _sn = obj_game.xmas.snakes[snakes[_i].who], _pad = set_uses_pad(_ks);
            hud_text(_x, 178, label(_i) + " " + _sn.name, 0.42, fa_center, _sn.colour);
            if (_ks == "" && xmas_cpu_on()) { body_text(_x, 204, "The computer plays him.", c_white, fa_center); body_text(_x, 220, "He pushes, he steals, he boasts.", c_white, fa_center); continue; }
            if (_ks == "") { body_text(_x, 204, "On the other PC, with the", c_white, fa_center); body_text(_x, 220, "same moves as you.", c_white, fa_center); continue; }
            body_text(_x, 196, "Skate: " + (_pad ? "Stick" : xmas_first_key(_ks, "left") + " " + (_ks == "p1" ? "Up" : xmas_first_key(_ks, "jump")) + " " + xmas_first_key(_ks, "down") + " " + xmas_first_key(_ks, "right")), c_white, fa_center);
            body_text(_x, 212, "Shoot (hold: harder), and steal: " + xmas_first_key(_ks, "tongue"), c_white, fa_center);
            body_text(_x, 228, "Dash into your rival: " + xmas_first_key(_ks, _pad ? "jump" : "parry"), c_white, fa_center);
        }
        body_text(320, 245, "Up or Down as you shoot: which corner. And mind the Bumbles, they hug!", make_colour_rgb(190, 210, 255), fa_center);
    };

    /// A supporter on the way to its place, as the stand fills up.
    static come = function(_s)
    {
        if (phase != "intro" || _s[$ "in_t"] == undefined || t > _s.in_t + 60) return _s;
        var _q = clamp((t - _s.in_t) / 60, 0, 1), _c = variable_clone(_s, 0);
        _c.x = lerp(_s.from_x, _s.x, _q);
        _c.y = lerp(_s.from_y, _s.y, _q) - abs(dsin(_q * 900)) * 7 * (1 - _q);
        return _c;
    };

    static draw_crowd = function()
    {
        for (var _i = 0; _i < array_length(seats); _i++)
        {
            var _s = seats[_i];
            if (phase == "intro" && _s[$ "in_t"] != undefined && t < _s.in_t) continue;
            draw_fan(come(_s), false);
        }
        // Their banners, over the front of the stand.
        var _open = (phase == "intro") ? part(240, 300) : 1;
        if (_open > 0) for (var _i = 0; _i < 2; _i++) { var _cloth = xmas_hockey_gear(snakes[_i].who).banner; draw_cloth(_cloth[0], _cloth[1], (_i == 0) ? 236 : 594, 163, 0.255 * _open, 1, 14, _i * 90); }
        var _st = rules.stand, _y = _st[2] - 36 - (_st[3] - 1) * 23;
        for (var _k = 0; _k < 4; _k++) xmas_lights(_st[0] + 15 + _k * 115.5, _y, _st[0] + 15 + (_k + 1) * 115.5, _y, 5, 9, 2.6);
        for (var _i = 0; _i < array_length(foot); _i++) if (phase != "intro" || t >= foot[_i].in_t) draw_fan(come(foot[_i]), false);
    };

    static draw_door = function()
    {
        var _a = at(-140 * size, -HOCKEY_Y), _b = at(-96 * size, -HOCKEY_Y), _s = _a[2];
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_rectangle(_a[0] + 3, _a[1] - 19 * _s, _b[0] - 3, _a[1] - 2 * _s, false);
        for (var _i = 0; _i < 6; _i++)
        {
            draw_set_colour((_i mod 2 == 0) ? make_colour_rgb(42, 165, 82) : c_white);
            draw_rectangle(lerp(_a[0] + 4, _b[0] - 4, _i / 6), _a[1] - 18 * _s, lerp(_a[0] + 4, _b[0] - 4, (_i + 1) / 6), _a[1] - 3 * _s, false);
        }
        draw_set_colour(c_white);
    };

    /// What lies on the ice: scratches, the frost in the creases, and where a snake shoots to.
    static draw_floor = function()
    {
        if (snakes[1].who == ARI && wipe > 900) draw_crease();
        draw_set_colour(make_colour_rgb(140, 180, 230));
        for (var _i = 0; _i < array_length(marks); _i++)
        {
            var _k = marks[_i];
            draw_set_alpha(min(0.6, _k.life / 500));
            draw_line_width(_k.x1, _k.y1, _k.x2, _k.y2, 1.2);
        }
        for (var _i = 0; _i < 2; _i++)
        {
            var _g = keepers[_i];
            if (_g.chill_t <= 0) continue;
            // (It grows out from the goal, and flashes.)
            var _r = HOCKEY_CREASE * (1 - _g.chill_t / 34), _c = at(_g.k * HOCKEY_GOAL, 0);
            draw_set_colour(((t div 3) mod 2 == 0) ? make_colour_rgb(120, 220, 255) : c_white);
            draw_set_alpha(0.6);
            var _px = 0, _py = 0;
            for (var _a = -90; _a <= 90; _a += 15)
            {
                var _e = at(_g.k * (HOCKEY_GOAL - dcos(_a) * _r), dsin(_a) * _r);
                if (_a > -90) draw_triangle(_c[0], _c[1], _px, _py, _e[0], _e[1], false);
                _px = _e[0];
                _py = _e[1];
            }
        }
        draw_set_alpha(1);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i];
            if (_p.charge < 5) continue;
            var _q = min(1, _p.charge / HOCKEY_CHARGE), _b = blade(_p);
            draw_set_colour(merge_colour(obj_game.xmas.snakes[_p.who].colour, make_colour_rgb(255, 60, 60), _q * 0.6));
            for (var _n = 1; _n <= 5; _n++)
            {
                var _e = at(_b[0] + dcos(_p.aim) * (_n * 22 * (0.5 + _q) + 8), _b[1] + dsin(_p.aim) * (_n * 22 * (0.5 + _q) + 8));
                draw_circle(_e[0], _e[1], (4.4 - _n * 0.4) * _e[2], false);
            }
        }
        draw_set_colour(c_white);
    };

    /// Ari's crease, in his violet (the picture of the rink has it in orange).
    static draw_crease = function()
    {
        var _c = at(HOCKEY_GOAL, 0), _px = 0, _py = 0;
        for (var _l = 0; _l < 2; _l++) for (var _a = -90; _a <= 90; _a += 6)
        {
            var _e = at(HOCKEY_GOAL - dcos(_a) * HOCKEY_CREASE, dsin(_a) * HOCKEY_CREASE);
            draw_set_colour((_l == 0) ? make_colour_rgb(176, 128, 226) : make_colour_rgb(96, 40, 150));
            if (_a > -90) { if (_l == 0) draw_triangle(_c[0], _c[1], _px, _py, _e[0], _e[1], false); else draw_line_width(_px, _py, _e[0], _e[1], 3); }
            _px = _e[0];
            _py = _e[1];
        }
        draw_set_colour(c_white);
    };

    /// The intro: the fair's island, as far as it's still there, and the carousel on its way up, under four huge balloons.
    static draw_leaving = function()
    {
        var _x = clamp(wipe - 180, 0, 600);
        if (_x < 600) draw_sprite_part_ext(spr_xmas_rinkisland, 1, _x * 1.5, 0, 900 - _x * 1.5, 270, 180 + _x, 185, 2 / 3, 2 / 3, c_white, 1);
        if (_x < 140) draw_kids();
        if (lift > 500) return;
        var _up = part(330, 372), _y = 304 - lift;
        if (lift > 0) { draw_shadow(480, 304, 90 * max(0.3, 1 - lift / 300), 0.3 * max(0, 1 - lift / 300)); }
        draw_carousel(480, _y);
        if (_up <= 0) return;
        for (var _i = 0; _i < 4; _i++)
        {
            var _bx = 480 + (_i - 1.5) * 52 + dsin(t * 3 + _i * 80) * 4, _by = _y - 80 - _up * 62 - ((_i == 1 || _i == 2) ? 26 * _up : 0), _k = 0.2 + 0.62 * _up;
            draw_set_colour(make_colour_rgb(255, 236, 170));
            draw_line_width(480 + (_i - 1.5) * 30, _y - 62, _bx, _by + 30 * _k, 1.8);
            draw_set_colour(c_white);
            draw_sprite_ext(spr_xmas_bauble, _i, _bx, _by, _k, _k, dsin(t * 4 + _i * 90) * 5, c_white, 1);
        }
    };

    /// The intro: the ice machine at the edge of the new ice, in a cloud of snow, with its penguin after it.
    static draw_laying = function()
    {
        draw_set_colour(c_white);
        for (var _i = 0; _i < 17; _i++)
        {
            draw_set_alpha(0.5 + 0.2 * dsin(t * 9 + _i * 70));
            var _r = 20 + 9 * dsin(t * 7 + _i * 130);
            draw_ellipse(wipe - _r + dsin(_i * 97 + t * 3) * 12, 194 + _i * 19 - _r * 0.7, wipe + _r + dsin(_i * 97 + t * 3) * 12, 194 + _i * 19 + _r * 0.7, false);
        }
        draw_set_alpha(1);
        draw_sprite_ext(spr_xmas_icemachine, 0, wipe + 30, 372 + abs(dsin(t * 34)) * -4, 0.95, 0.95, dsin(t * 27) * 5, c_white, 1);
        draw_sprite_ext(spr_xmas_penguin, (t div 5) mod 2, wipe - 78, 352 - abs(dsin(t * 14)) * 6, 1.5, 1.5, 0, c_white, 1);
    };

    /// A line on the goal, from [x, y, z] to another, _w wide.
    static bar = function(_p, _q, _w)
    {
        var _a = at(_p[0], _p[1], _p[2]), _b = at(_q[0], _q[1], _q[2]);
        draw_line_width(_a[0], _a[1], _b[0], _b[1], _w * _a[2]);
    };

    /// A line of the net. With the puck in it, it gives way to that, in so many _parts.
    static strand = function(_p, _q, _parts)
    {
        if (puck.state != "net" || puck.x * _p[0] < 0) { bar(_p, _q, 1.2); return; }
        var _last = give(_p);
        for (var _i = 1; _i <= _parts; _i++)
        {
            var _u = _i / _parts, _next = give([lerp(_p[0], _q[0], _u), lerp(_p[1], _q[1], _u), lerp(_p[2], _q[2], _u)]);
            bar(_last, _next, 1.2);
            _last = _next;
        }
    };

    /// Where the place _p of the net is, when the puck pushes it out: at the back, and at the side.
    static give = function(_p)
    {
        var _in = abs(_p[0]) - HOCKEY_GOAL, _at = abs(puck.x) - HOCKEY_GOAL, _near = exp(-sqr((_p[2] - puck.z - 6) / 30)), _k = sign(_p[0]);
        if (abs(_p[1]) < HOCKEY_MOUTH - 1)
        {
            var _push = max(0, _at + 22 - HOCKEY_DEEP) * exp(-sqr((_p[1] - puck.y) / 30)) * _near;
            return [_p[0] + _k * _push * 1.5, _p[1], _p[2]];
        }
        var _side = sign(_p[1]), _out = max(0, puck.y * _side + 22 - HOCKEY_MOUTH) * exp(-sqr((_in - _at) / 22)) * _near, _back = max(0, _at + 22 - HOCKEY_DEEP) * exp(-sqr((_p[1] - puck.y) / 30)) * _near * clamp(_in / HOCKEY_DEEP, 0, 1);
        return [_p[0] + _k * _back * 1.5, _p[1] + _side * _out * 1.5, _p[2]];
    };

    /// A post or bar of the goal, striped like a candy cane.
    static cane = function(_p, _q)
    {
        draw_set_colour(make_colour_rgb(42, 26, 48));
        bar(_p, _q, 9);
        var _n = max(3, round(point_distance_3d(_p[0], _p[1], _p[2], _q[0], _q[1], _q[2]) / 9));
        for (var _i = 0; _i < _n; _i++)
        {
            draw_set_colour((_i mod 2 == 0) ? make_colour_rgb(226, 40, 60) : c_white);
            var _u = _i / _n, _v = (_i + 1) / _n;
            bar([lerp(_p[0], _q[0], _u), lerp(_p[1], _q[1], _u), lerp(_p[2], _q[2], _u)], [lerp(_p[0], _q[0], _v), lerp(_p[1], _q[1], _v), lerp(_p[2], _q[2], _v)], 5.6);
        }
    };

    /// The goal of player _i: its net and all but the near post, which come behind the goalkeeper...
    static draw_goal_far = function(_i)
    {
        var _k = _i * 2 - 1, _x = _k * HOCKEY_GOAL, _m = HOCKEY_MOUTH, _z = drop[_i], _back = _x + _k * HOCKEY_DEEP, _h = HOCKEY_HIGH;
        draw_set_colour(make_colour_rgb(30, 30, 90));
        draw_set_alpha(0.18);
        var _a = at(_x, -_m), _b = at(_x, _m), _c = at(_back, _m), _d = at(_back, -_m);
        draw_triangle(_a[0], _a[1], _b[0], _b[1], _c[0], _c[1], false);
        draw_triangle(_a[0], _a[1], _c[0], _c[1], _d[0], _d[1], false);
        draw_set_colour(c_white);
        draw_set_alpha(0.75);
        for (var _n = 0; _n <= 10; _n++) { var _y = lerp(-_m, _m, _n / 10); bar([_x, _y, _z + _h], [_x + _k * HOCKEY_DEEP * 0.6, _y, _z + _h * 0.85], 1.2); strand([_x + _k * HOCKEY_DEEP * 0.6, _y, _z + _h * 0.85], [_back, _y, _z], 6); }
        for (var _n = 1; _n <= 6; _n++) { var _q = _n / 6; strand([_x + _k * HOCKEY_DEEP * (0.6 + 0.4 * _q), -_m, _z + _h * 0.85 * (1 - _q)], [_x + _k * HOCKEY_DEEP * (0.6 + 0.4 * _q), _m, _z + _h * 0.85 * (1 - _q)], 26); }
        draw_net_side(_x, -_m, _k, _z);
        draw_set_alpha(1);
        cane([_x, -_m, _z], [_x, -_m, _z + _h]);
        cane([_x, -_m, _z + _h], [_x, _m, _z + _h]);
        draw_set_colour(c_white);
    };

    /// ... and its near side.
    static draw_goal_near = function(_i)
    {
        var _k = _i * 2 - 1, _x = _k * HOCKEY_GOAL, _z = drop[_i];
        draw_set_alpha(0.6);
        draw_net_side(_x, HOCKEY_MOUTH, _k, _z);
        draw_set_alpha(1);
        cane([_x, HOCKEY_MOUTH, _z], [_x, HOCKEY_MOUTH, _z + HOCKEY_HIGH]);
        draw_set_colour(c_white);
    };

    static draw_net_side = function(_x, _y, _k, _z)
    {
        draw_set_colour(c_white);
        for (var _n = 1; _n <= 4; _n++)
        {
            var _q = _n / 4;
            strand([_x + _k * HOCKEY_DEEP * _q, _y, _z], [_x + _k * HOCKEY_DEEP * _q, _y, _z + net_top(HOCKEY_DEEP * _q)], 5);
            strand([_x, _y, _z + HOCKEY_HIGH * (_n - 1) / 4], [_x + _k * HOCKEY_DEEP * (1 - (_n - 1) * 0.12), _y, _z + HOCKEY_HIGH * (_n - 1) / 4 * 0.85], 6);
        }
        bar([_x, _y, _z + HOCKEY_HIGH], [_x + _k * HOCKEY_DEEP * 0.6, _y, _z + HOCKEY_HIGH * 0.85], 2);
        bar([_x + _k * HOCKEY_DEEP * 0.6, _y, _z + HOCKEY_HIGH * 0.85], [_x + _k * HOCKEY_DEEP, _y, _z], 2);
    };

    static draw_keeper = function(_g)
    {
        var _a = at(_g.x, _g.y), _s = _a[2] * 0.357, _pose = (_g.cast_t > 0) ? 1 : ((_g.save_t > 0) ? 2 : 0), _bob = (_pose == 0) ? dsin(t * 4 + _g.pid * 90) * 1.5 : 0;
        draw_set_alpha(_g.show);
        draw_shadow(_a[0], _a[1], 34 * _a[2], 0.32 * _g.show);
        if (_g.cast_t > 0)
        {
            // (From his bell.)
            var _c = at(_g.x, _g.y, 96);
            gpu_set_blendmode(bm_add);
            draw_circle_colour(_c[0] - _g.k * 50 * _a[2], _c[1], (26 + 7 * dsin(t * 30)) * _a[2], make_colour_rgb(90, 190, 255), c_black, false);
            gpu_set_blendmode(bm_normal);
        }
        var _ari = snakes[_g.pid].who == ARI;
        draw_sprite_ext(_ari ? spr_xmas_arikrampus : spr_xmas_krampus, (_ari ? 0 : _g.pid * 3) + _pose, _a[0], _a[1] + 4 * _a[2], -_g.k * _s, _s * (1 + _bob * 0.006), (_pose == 2) ? _g.k * 5 : 0, c_white, _g.show);
        draw_set_alpha(1);
    };

    static draw_bumble = function(_b)
    {
        var _a = at(_b.x, _b.y, _b.z), _f = at(_b.x, _b.y), _s = _a[2] * HOCKEY_SMALL, _run = _b.state == "chase" || _b.state == "fetch" || _b.state == "home", _pose = 0, _hop = 0;
        if (_b.state == "hug") _pose = 4;
        else if (_b.state == "carry") { _pose = 5 + (t div 6) mod 2; _hop = abs(dsin(t * 15)) * 6; }
        else if (_run) { _pose = 2 + (t div 6) mod 2; _hop = abs(dsin(t * 15)) * 6; }
        else if ((t + _b.odd * 3) mod 260 < 90 || cheer[0] > 0 || cheer[array_length(cheer) - 1] > 0) _pose = 1;
        var _squash = (_pose == 4) ? 1 + 0.05 * dsin(t * 14) : 1 + 0.02 * dsin(t * 4 + _b.odd);
        draw_shadow(_f[0], _f[1], 26 * _f[2], 0.3);
        // (He rolls about his middle.)
        var _x = _a[0], _y = _a[1] + 5 * _a[2] - _hop * _a[2];
        if (_b.roll != 0) { _x += lengthdir_x(80 * _s, _b.roll - 90); _y += -80 * _s + lengthdir_y(80 * _s, _b.roll - 90); }
        draw_sprite_ext(spr_xmas_bumble, _pose, _x, _y, _b.face * _s * _squash, _s / _squash, _b.roll + ((_pose == 1) ? dsin(t * 9) * 3 : 0), c_white, 1);
        if (_b.state == "carry") draw_puck(puck);
        if (_b.state != "chase") return;
        // A heart: he's coming!
        var _hx = _a[0], _hy = _a[1] - (69 + 4 * dsin(t * 14)) * _a[2], _r = 4.6 * _a[2];
        draw_set_colour(make_colour_rgb(255, 80, 130));
        draw_circle(_hx - _r * 0.8, _hy, _r, false);
        draw_circle(_hx + _r * 0.8, _hy, _r, false);
        draw_triangle(_hx - _r * 1.75, _hy + _r * 0.45, _hx + _r * 1.75, _hy + _r * 0.45, _hx, _hy + _r * 2.3, false);
        draw_set_colour(c_white);
    };

    /// A spike of a frost wall (_o.n: which one).
    static draw_wall = function(_o)
    {
        var _w = _o.w, _up = min(1, _w.age / 8, (HOCKEY_WALL_T - _w.age) / 8 + 0.1), _a = at(_w.x, _w.y + _o.n * HOCKEY_WALL / 2.4), _k = (1.15 - abs(_o.n) * 0.12) * _a[2];
        draw_sprite_ext(spr_xmas_frostwave, 0, _a[0], _a[1] + 3 * _a[2], ((_o.n mod 2 == 0) ? 1 : -1) * _k * 0.85, _k * 1.25 * _up, 0, c_white, 0.95);
    };

    static draw_ref = function(_r)
    {
        var _a = at(_r.x, _r.y), _s = _a[2] * 1.05, _go = _r.walk || phase == "intro" && t < 1196;
        draw_shadow(_a[0], _a[1], 17 * _a[2]);
        draw_sprite_ext(spr_xmas_referee, (_r.up > 0) ? 2 : (_go ? (t div 7) mod 2 : 0), _a[0], _a[1] + 3 * _a[2], _r.face * _s, _s, _go ? dsin(t * 13) * 4 : 0, c_white, 1);
    };

    static draw_puck = function(_u)
    {
        var _a = at(_u.x, _u.y, _u.z), _f = at(_u.x, _u.y), _s = _a[2] * 0.46;
        if (_u.state != "bumble") draw_shadow(_f[0], _f[1] + 3 * _f[2], 15 * _f[2], 0.35);
        var _v = point_distance(0, 0, _u.vx, _u.vy);
        if (_u.state == "free" && _v > 7)
        {
            // Its trail.
            for (var _n = 1; _n <= 5; _n++)
            {
                var _b = at(_u.x - _u.vx * _n * 1.2, _u.y - _u.vy * _n * 1.2, _u.z);
                draw_set_alpha(0.35 - _n * 0.06);
                draw_set_colour(make_colour_rgb(255, 90, 110));
                draw_ellipse(_b[0] - 12 * _b[2], _b[1] - 7 * _b[2], _b[0] + 12 * _b[2], _b[1] + 7 * _b[2], false);
            }
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        draw_sprite_ext(spr_xmas_hisspuck, floor(_u.turn / 45) mod 8, _a[0], _a[1], _s, _s, 0, c_white, 1);
    };

    /// Snake _p with its stick, and what has got it.
    static draw_player = function(_p)
    {
        var _behind = abs(angle_difference(_p.h, -90)) < 62;        // (it goes away from the players: its stick is behind it)
        if (_behind) draw_stick(_p);
        draw_skater(_p);
        if (!_behind) draw_stick(_p);
        if (_p.ice_t > 0)
        {
            var _a = at(_p.x, _p.y), _j = (_p.ice_t < 24) ? random_range(-1.4, 1.4) : 0;
            draw_sprite_ext(spr_xmas_iceblock, 0, _a[0] + _j - _p.face * 5 * _a[2], _a[1] + 22 * _a[2], 0.85 * _a[2], 0.75 * _a[2], 0, c_white, 1);
        }
    };

    /// The stick: from its mouth to the ice, with the tongue once round it.
    static draw_stick = function(_p)
    {
        if (_p.hat && t < 1080 || winner == _p.pid && end_t > 24) return;
        var _a = at(_p.x, _p.y, _p.z), _s = _a[2], _b = blade(_p), _e = at(_b[0], _b[1]), _up = _p.stick_z;
        var _x = _a[0] + _p.face * 15 * _s, _y = _a[1] + 2 * _s - _up, _tx = _e[0], _ty = _e[1] + 3 * _e[2] - _up, _ang = point_direction(_x, _y, _tx, _ty), _len = max(14 * _s, point_distance(_x, _y, _tx, _ty));
        var _k = 0.44 * _s;
        var _stick = xmas_hockey_gear(_p.who).stick;
        draw_sprite_ext(_stick[0], _stick[1], _x, _y, _len / 100, _k * _p.face, _ang, c_white, 1);
        if (_up > 4) return;
        // The tongue comes out of the mouth, goes once round the stick, and its tip looks out.
        static _dark = make_colour_rgb(140, 10, 40), _pink = make_colour_rgb(255, 90, 130);
        var _ux = lengthdir_x(1, _ang), _uy = lengthdir_y(1, _ang), _nx = -_uy, _ny = _ux;
        for (var _l = 0; _l < 2; _l++)
        {
            var _w = (6.6 - _l * 3) * _s;
            draw_set_colour((_l == 0) ? _dark : _pink);
            draw_line_width(_x - _p.face * 7 * _s, _y + 1 * _s, _x + _ux * 5 * _s - _nx * 4 * _s, _y + _uy * 5 * _s - _ny * 4 * _s, _w);
            draw_line_width(_x + _ux * 4 * _s - _nx * 4.6 * _s, _y + _uy * 4 * _s - _ny * 4.6 * _s, _x + _ux * 8 * _s + _nx * 4.6 * _s, _y + _uy * 8 * _s + _ny * 4.6 * _s, _w);
            draw_line_width(_x + _ux * 8 * _s + _nx * 4.6 * _s, _y + _uy * 8 * _s + _ny * 4.6 * _s, _x + _ux * 11 * _s + _nx * 8 * _s, _y + _uy * 11 * _s + _ny * 8 * _s, _w * 0.8);
        }
        draw_set_colour(c_white);
    };

    /// The head: with its helmet, over its bare head (until it has one, with its hat).
    static draw_head = function(_p, _sn, _x, _y, _s, _low, _alpha, _won, _go, _w)
    {
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_won || _p.dash_t > 0 || cheer[_p.who] > 100) _f = 2;
        if (_p.knock_t > 0 || _p.ice_t > 0 || _p.hug_t > 0 || (winner >= 0 && winner < 2 && !_won)) _f = 3;
        var _wide = _won ? dcos(end_t * 13) : _p.face, _turn = _p.spin, _k = _s * SKATE_SIZE;
        if (abs(_wide) < 0.15) _wide = 0.15;
        if (_turn == 0 && !_won) _turn = -dsin(_p.h) * 18 * _p.face + sin(_w) * 3 * _go;
        var _top = _y + (-5 + sin(_w) * 1.2 * _go) * _s;
        draw_sprite_ext(spr_xmas_skate, 0, _x + dsin(t * 9) * 4 * _go * _s, _y + 5 * _s, _wide * 1.1 * _s, 1.1 * _s, 0, c_white, _alpha);
        draw_sprite_ext(_p.hat ? _sn.head : _sn.bare_head, _f, _x, _top, _wide * _k, _k, _turn, chill(_p), _alpha);
        var _helmet = xmas_hockey_gear(_p.who).helmet;
        if (!_p.hat || t > 1050) draw_sprite_ext(_helmet[0], _helmet[1], _x, _top - _p.helmet_z, _wide * _k * 0.5, _k * 0.5, _turn, c_white, _alpha);
    };

    /// The scoreboard (640 x 360): the names, the goals as pucks, and the clock.
    static draw_board = function()
    {
        var _left = ceil(clock_t / 60), _late = clock_t < 1800 && (t div 20) mod 2 == 0;
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_roundrect_ext(196, 2, 444, 36, 10, 10, false);
        draw_set_colour(make_colour_rgb(20, 16, 50));
        draw_roundrect_ext(198, 4, 442, 34, 8, 8, false);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _sn = obj_game.xmas.snakes[_p.who], _x = 320 + (_i * 2 - 1) * 46;
            hud_text(320 + (_i * 2 - 1) * 116, 4, _sn.name, 0.4, (_i == 0) ? fa_left : fa_right, _sn.colour);
            for (var _n = 0; _n < HOCKEY_WIN; _n++) draw_sprite_ext(spr_xmas_hisspuck, 0, 320 + (_i * 2 - 1) * (108 - _n * 18), 27, 0.2, 0.2, 0, (_n < _p.goals) ? c_white : make_colour_rgb(60, 54, 90), 1);
            hud_text(_x, 6, string(_p.goals), 0.8, fa_center, c_white);
            hud_text((_i == 0) ? 8 : 632, 4, label(_i), 0.42, (_i == 0) ? fa_left : fa_right, _sn.colour);
        }
        hud_text(320, 10, string(_left div 60) + ":" + ((_left mod 60 < 10) ? "0" : "") + string(_left mod 60), 0.58, fa_center, _late ? make_colour_rgb(255, 110, 100) : make_colour_rgb(255, 230, 120));
    };

    static draw_over = function()
    {
        if (!draw_results((winner == 2) ? "IT'S A DRAW!" : obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", "REMATCH", tally() ?? "")) return;
        if (over_t > 70 && chooses()) body_text(320, 310, "1 - " + string(xmas_skate_races()) + ": choose a level", make_colour_rgb(190, 210, 255), fa_center);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _n = keepers[_i].saves;
            draw_result(_i, _p.who, winner == _i, winner != 2, string(_p.goals) + ((_p.goals == 1) ? " GOAL" : " GOALS"));
            body_text(210 + _i * 220, 250, string(_p.shots) + ((_p.shots == 1) ? " shot, " : " shots, ") + string(_n) + ((_n == 1) ? " save" : " saves") + " by Krampus", make_colour_rgb(190, 210, 255), fa_center);
        }
    };

    // ---------- The full house (here, as fence has to be known) ----------
    // Those who watched the fair's race sit there already; the others come with the intro (in_t: when, from_x and from_y: from where).
    var _late = function(_s, _from_x, _from_y) { _s.in_t = 70 + irandom(170); _s.from_x = _from_x; _s.from_y = _from_y; return _s; };
    var _house = xmas_skate_house(rules.stand, _first), _here = array_length(seats);
    for (var _i = 0; _i < array_length(_house); _i++)
    {
        var _s = _house[_i], _ok = true;
        for (var _n = 0; _n < _here; _n++) if (abs(seats[_n].y - _s.y) < 4 && abs(seats[_n].x - _s.x) < 20) _ok = false;
        if (_ok) array_push(seats, _late(_s, (_s.x < 480) ? -40 : 1000, _s.y));
    }
    array_sort(seats, function(_a, _b) { return sign(_a.y - _b.y); });
    var _out = function(_x, _y)
    {
        var _s = (_y + 225) / 600;
        return fence((_x - 480) / _s * size, (1131 - 1000 / _s) * size).d / size;
    };
    for (var _y = 222; _y < 340; _y += 13) for (var _x = 10 + random(8); _x < 180; _x += random_range(23, 28)) for (var _k = 0; _k < 2; _k++)
    {
        var _sx = (_k == 0) ? _x : 960 - _x;
        if (min(_out(_sx - 10, _y), _out(_sx + 10, _y)) > 34) array_push(foot, _late(xmas_skate_supporter(_sx, _y, 0.86 + (_y - 196) * 0.002, (_k == 0) ? _first : 1 - _first), (_k == 0) ? -40 : 1000, _y));
    }
    for (var _y = 520; _y < 590; _y += 17) for (var _x = 6 + random(12); _x < 955; _x += random_range(26, 33))
    {
        if (min(_out(_x - 14, _y - 44), _out(_x + 14, _y - 44)) > -9) array_push(near, _late(xmas_skate_supporter(_x, _y + 8, 1.02, (_x < 480) ? _first : 1 - _first, "back"), _x, 620));
    }
    if (!_intro) { place_bumbles(true); begin_ready(); }
    else for (var _i = 0; _i < 2; _i++) snakes[_i].y = -2000;
}
