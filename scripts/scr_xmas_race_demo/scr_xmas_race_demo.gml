/// DOWNHILL HISS, HOW TO PLAY: the pages before the snowboard race (see scr_xmas_howto), for somebody who has never
/// played such a game. The race in their window is the real one (HissRace), so it always shows the rules, speeds and
/// sizes as they are in scr_xmas_race; only what lies on the slope is put there by hand, and its two snakes are played
/// by the scripts below. The snake of the player at this PC is the one that shows how it's done.
///
/// A page has a few short scenes, one after another: scenes_of lists them, set_up sets a scene up, teach and rival say
/// what the two snakes press in it, and over ends it.
#macro RACETO_Y 2000            // where on the slope a scene begins
#macro RACETO_ZOOM 0.72         // how big the slope is in the window

/// The pages' places in the list below.
enum RACETO { TURN, DEEP, JUMP, FASTER, GIFTS, ANNOY }

/// The pages. _first: player 1's snake; _me: the player whose snake shows it (online: this PC's).
function xmas_race_howto(_first, _me)
{
    static _turn = { acts: ["left", "right"], label: ["TURN"] };
    static _pages =
    [
        {
            title: "TURN AND TUCK",
            text: ["Left and right turn your board. Hold the tuck key, and you ride faster...",
                   "... but tucked you hardly turn! Let go of it before a tight turn."],
            keys: [_turn, { acts: ["down"], label: ["HOLD: TUCK", "(FASTER)"] }],
        },
        {
            title: "DEEP SNOW",
            text: ["At both sides of the slope the snow is deep, and you ride much slower in it.",
                   "Did you end up there? Get back onto the slope!"],
            keys: [_turn],
        },
        {
            title: "JUMP OR STEER?",
            text: ["Logs and rocks are low: jump over them.",
                   "Trees and snowmen are too tall for that: steer around them!"],
            keys: [{ acts: ["jump"], label: ["JUMP"] }, _turn],
        },
        {
            title: "GET FASTER!",
            text: ["Ride between two red flags for a burst of speed. In the air off a ramp, press jump again",
                   "for a trick: land it, and you get faster too. But start it too late, and you fall!"],
            keys: [_turn, { acts: ["jump"], label: ["IN THE AIR OFF", "A RAMP: TRICK"] }],
        },
        {
            title: "PRESENTS",
            text: ["Ride into a present to get it, then press the key to use it. The colour tells what's in it:",
                   "red is a snowball, yellow is speed, and blue is a blizzard that slows your rival."],
            keys: [{ acts: ["tongue"], label: ["USE YOUR", "PRESENT"] }, { acts: ["jump"], label: ["DODGE A", "SNOWBALL"] }, { acts: ["left", "right"], label: ["OUT OF A", "BLIZZARD'S WAY"] }],
        },
        {
            title: "ANNOY YOUR RIVAL",
            text: ["Throw snow back with your tail, and a rival behind you can't see (it slows you a little).",
                   "Steer into your rival, and off they go: for a moment they can't steer!"],
            keys: [{ acts: ["parry"], label: ["THROW SNOW", "BEHIND YOU"] }, { acts: ["left", "right"], label: ["BUMP INTO", "YOUR RIVAL"] }],
        },
    ];
    return new HissHowTo("DOWNHILL HISS", _pages, method({ first: _first, me: _me }, function(_page) { return new HissRaceDemo(first, me, _page); }));
}

/// The race in the window of page _page (a RACETO).
function HissRaceDemo(_first, _me, _page) : HissRace(_first, 1) constructor
{
    page = _page;
    teacher = _me;              // the snake that shows it; the other one is its rival
    mirrored = false;           // (left is left for both players)
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    lit = { left: 0, right: 0, down: 0, jump: 0, tongue: 0, parry: 0 };
    tags = true;
    tag_size = 0.42;            // (the window is small)
    view_w = HOWTO_W / RACETO_ZOOM;
    ticks = 0;                  // steps, counting those left out in slow motion
    at = 0;                     // the scene
    scene = "";                 // ... its name
    scene_t = 0;                // ... and steps since it began
    close_t = -1;                 // steps until it's over, once all was shown
    slow = false;               // slow motion
    back = 105;                 // how much of the slope behind the snake the window shows
    seen = false;               // what the scene is about has happened

    label = function(_pid) { return (_pid == teacher) ? "YOU" : "RIVAL"; };
    sound = function(_name) { if (!quiet) obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!quiet) xmas_sfx(_name); };
    finish = function() {};
    camera = function(_p)
    {
        _p.cam_x = 0;
        _p.cam_y = _p.y - RACE_HORIZON - back - _p.z * 0.35;
    };

    controls = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
        if (_p.pid != teacher) { rival(_p, _c); return _c; }
        teach(_p, _c);
        if (_c.left) lit.left = 4;
        if (_c.right) lit.right = 4;
        if (_c.down) lit.down = 3;
        if (_c.jump_pressed) lit.jump = 16;
        if (_c.tongue) lit.tongue = 16;
        if (_c.parry) lit.parry = 16;
        return _c;
    };

    race_step = step;
    step = function()
    {
        // (In slow motion every other step is left out.)
        ticks++;
        if (slow && ticks mod 2 == 0) return;
        var _names = ["left", "right", "down", "jump", "tongue", "parry"];
        for (var _i = 0; _i < 6; _i++) if (lit[$ _names[_i]] > 0) lit[$ _names[_i]]--;
        scene_t++;
        race_step();
        if (close_t > 0) close_t--;
        // (The last number is only in case something didn't happen.)
        if (close_t != 0 && scene_t < 700) return;
        if (at + 1 < array_length(scenes_of())) set_up(at + 1); else done = true;
    };

    // ---------- The scenes ----------

    /// The scenes of this page.
    static scenes_of = function()
    {
        static _all = [["weave", "tuck", "wide", "free"], ["deep"], ["low", "tall", "around"], ["flags", "trick", "late"], ["ball", "gust", "storm", "dodge", "flee"], ["tail", "bump"]];
        return _all[page];
    };

    /// Sets scene _at up.
    static set_up = function(_at)
    {
        at = _at;
        scene = scenes_of()[_at];
        scene_t = 0;
        close_t = -1;
        slow = false;
        seen = false;
        hint = "";
        balls = [];
        clods = [];
        storms = [];
        bits = [];
        broken = [];
        bump_t = 0;
        // (The slope was built as for a race: only what's on its banks stays.)
        for (var _i = 0; _i < array_length(rows); _i++) rows[_i] = array_filter(rows[_i], function(_o) { return _o.kind == "edge"; });
        var _me = riders[teacher], _it = riders[1 - teacher];
        back = 105;
        switch (scene)
        {
            case "weave":
                place(_me, 0, 0);
                away(_it);
                things([["pine", 0, 250], ["pine", 58, 480], ["pine", 4, 710], ["pine", -112, 180], ["pine", 130, 330], ["pine", -100, 560], ["pine", 134, 640], ["pine", -120, 820]]);
                break;
            case "tuck":
                back = 140;
                place(_me, -50, 0);
                place(_it, 50, 0);
                things([["pine", -140, 260], ["pine", 142, 480], ["pine", -136, 760], ["pine", 140, 980]]);
                break;
            case "wide":
            case "free":
                place(_me, 0, 0, RACE_TUCK);
                away(_it);
                things([["pine", -34, 402], ["pine", 2, 394], ["pine", 38, 404], ["pine", 70, 396], ["pine", -128, 250], ["pine", 136, 520], ["pine", -110, 640]]);
                break;
            case "deep":
                place(_me, -70, 0);
                place(_it, 60, 0);
                things([["pine", 138, 260], ["pine", 130, 620], ["pine", 142, 900]]);
                break;
            case "low":
                place(_me, 0, 0);
                away(_it);
                things([["log", -117, 330], ["log", 0, 335], ["log", 117, 330], ["rock", 0, 620], ["rock", -66, 640], ["rock", 72, 610]]);
                break;
            case "tall":
                place(_me, 0, 0);
                away(_it);
                things([["pine", 0, 330], ["pine", -120, 260], ["pine", 126, 400]]);
                break;
            case "around":
                place(_me, 0, 0);
                away(_it);
                things([["pine", 0, 290], ["snowman", 58, 530], ["pine", -124, 420], ["snowman", 134, 300], ["pine", 130, 660]]);
                break;
            case "flags":
                place(_me, -40, 0);
                place(_it, -110, 0);
                things([["gate", 40, 330]]);
                break;
            case "trick":
            case "late":
                back = 110;
                place(_me, 0, 0);
                if (scene == "trick") place(_it, 110, 0); else away(_it);
                ramp(0, RACETO_Y + 330);
                things([["rock", -20, 480], ["rock", 40, 530], ["rock", -70, 545]]);
                break;
            case "ball":
            case "gust":
            case "storm":
                place(_me, 0, 0);
                place(_it, 52, (scene == "gust") ? 50 : 105);
                // (All three, as in a race, the one it's about in the snake's way.)
                var _in = (scene == "ball") ? [1, 0, 2] : ((scene == "gust") ? [2, 1, 0] : [0, 2, 1]);
                for (var _i = 0; _i < 3; _i++) put("gift", (_i - 1) * 78, RACETO_Y + 270).item = _in[_i];
                break;
            case "dodge":
                back = 180;
                place(_me, 0, 0);
                place(_it, 14, -112);
                _it.item = 0;
                break;
            case "flee":
                back = 110;
                place(_me, 0, 0);
                place(_it, 0, -560);
                _it.item = 2;
                things([["pine", -124, 360], ["pine", -110, 620]]);
                break;
            case "tail":
                // (A little to the side: it mustn't run into the one that brakes.)
                back = 180;
                place(_me, 0, 0);
                place(_it, 32, -100);
                break;
            case "bump":
                // (A little behind, so it's hit at its front, and thrown the other way.)
                back = 140;
                place(_me, -80, 0);
                place(_it, 40, -34);
                break;
        }
        for (var _i = 0; _i < array_length(rows); _i++) array_sort(rows[_i], function(_a, _b) { return sign(_a.y - _b.y); });
        for (var _i = 0; _i < 2; _i++) camera(riders[_i]);
    };

    /// Puts things on the slope: [kind, x, how far down the scene].
    static things = function(_list)
    {
        for (var _i = 0; _i < array_length(_list); _i++) put(_list[_i][0], _list[_i][1], RACETO_Y + _list[_i][2]);
    };

    /// Snake _p is at _x, _down the scene, riding straight at speed _v, with nothing going on.
    static place = function(_p, _x, _down, _v = RACE_BASE)
    {
        static _none = ["z", "ang", "vz", "kick", "trick_t", "tricks", "crash_t", "safe_t", "boost_t", "slow_t", "face_t", "brake_t", "dig_t", "hit_t", "item_t", "shake", "flap", "note_t"];
        for (var _i = 0; _i < array_length(_none); _i++) _p[$ _none[_i]] = 0;
        _p.x = _x;
        _p.y = RACETO_Y + _down;
        _p.v = _v;
        _p.air = "";
        _p.icy = false;
        _p.tuck = _v > RACE_BASE;
        _p.item = -1;
        _p.time = -1;
        _p.trail = [];
        _p.angs = array_create(array_length(_p.angs), 0);
    };

    /// Snake _p isn't in this scene.
    static away = function(_p) { place(_p, 0, -1000, 0); _p.time = 0; };

    /// All was shown: the scene ends in _n steps.
    static over = function(_n) { if (close_t < 0) close_t = _n; };

    // ---------- What the two do ----------

    /// The snake that shows how it's done: what it presses now goes in _c.
    static teach = function(_p, _c)
    {
        var _it = riders[1 - teacher], _d = _p.y - RACETO_Y;
        switch (scene)
        {
            case "weave":
                hint = "LEFT AND RIGHT: TURN";
                steer(_p, _c, (_d < 250) ? 60 : ((_d < 480) ? -6 : 66));
                if (_d > 780) over(10);
                break;

            case "tuck":
                hint = (scene_t < 40) ? "THE SAME SPEED..." : "HOLD THE TUCK KEY: FASTER!";
                _c.down = scene_t >= 40;
                if (scene_t > 180) over(1);
                break;

            case "wide":
                // (Too slow round the trees.)
                hint = (_p.crash_t > 0) ? "OUCH! LET GO OF IT FIRST!" : ((_d < 130) ? "TUCKED..." : "... YOU HARDLY TURN!");
                slow = _d > 200 && _p.crash_t == 0;
                _c.down = true;
                _c.right = _d > 240;
                if (_p.crash_t > 0) over(45);
                break;

            case "free":
                hint = (_d < 130) ? "NOW LET GO OF IT..." : "... AND TURN!";
                slow = _d > 200 && _d < 420;
                _c.down = _d < 200;
                if (_d > 240) steer(_p, _c, 106, 90);
                if (_d > 520) over(20);
                break;

            case "deep":
                if (!seen && abs(_p.x) < RACE_SIDE) hint = "TOO FAR TO THE SIDE...";
                else if (!seen) { hint = "DEEP SNOW: SO SLOW!"; if (_p.v < RACE_BASE * 0.62 && ++_p.stuck_t > 60) seen = true; }
                else hint = (abs(_p.x) < RACE_SIDE - 10) ? "FAST AGAIN!" : "BACK ONTO THE SLOPE!";
                if (scene_t > 25) steer(_p, _c, seen ? -90 : -(RACE_SIDE + 12), 40);
                if (seen && abs(_p.x) < 110) over(50);
                break;

            case "low":
                hint = (_d < 420) ? "A LOG: JUMP!" : "A ROCK: JUMP!";
                hop(_p, _c, (_d < 420) ? 335 : 620);
                if (_d > 720) over(10);
                break;

            case "tall":
                hint = (_p.crash_t > 0) ? "OUCH! TOO TALL!" : "JUMP OVER A TREE?";
                hop(_p, _c, 330);
                if (_p.crash_t > 0) over(45);
                break;

            case "around":
                hint = (_d < 330) ? "A TREE: AROUND IT!" : "A SNOWMAN: AROUND HIM!";
                steer(_p, _c, (_d < 330) ? 56 : -14);
                if (_d > 640) over(10);
                break;

            case "flags":
                if (_p.boost_t > 0) seen = true;
                hint = seen ? "FASTER!" : "BETWEEN THE RED FLAGS...";
                if (_d > 60) steer(_p, _c, 40);
                if (seen) over(100);
                break;

            case "trick":
                if (_p.tricks > 0 && _p.air == "") seen = true;
                hint = seen ? "LANDED: FASTER!" : ((_p.air == "ramp") ? "JUMP AGAIN: A TRICK!" : "OVER THE RAMP...");
                slow = _p.air == "ramp";
                _c.jump_pressed = _p.air == "ramp" && _p.tricks == 0 && _p.trick_t == 0 && _p.vz < 4.4;
                if (seen) over(90);
                break;

            case "late":
                hint = (_p.crash_t > 0) ? "YOU MUST BE DONE BEFORE YOU LAND!" : ((_p.trick_t > 0) ? "TOO LATE..." : "WAITING TOO LONG...");
                slow = _p.air == "ramp" && _p.vz < 0;
                _c.jump_pressed = _p.air == "ramp" && _p.trick_t == 0 && _p.vz < -2.6;
                if (_p.crash_t > 0) over(48);
                break;

            case "ball":
                if (_it.crash_t > 0) seen = true;
                hint = seen ? "SPLAT! NOW PASS!" : ((array_length(balls) > 0) ? "IT CHASES YOUR RIVAL!" : "RED: A SNOWBALL");
                open_it(_p, _c);
                if (seen) over(48);
                break;

            case "gust":
                if (_p.boost_t > 0) seen = true;
                hint = seen ? "WHOOSH!" : "YELLOW: SPEED";
                open_it(_p, _c);
                if (seen) over(95);
                break;

            case "storm":
                if (_it.slow_t > 0) seen = true;
                hint = seen ? "YOUR RIVAL IS SLOW NOW!" : ((array_length(storms) > 0) ? "THERE IT GOES!" : "BLUE: A BLIZZARD");
                open_it(_p, _c);
                if (seen) over(90);
                break;

            case "dodge":
                var _far = 999;
                if (array_length(balls) > 0) _far = point_distance(balls[0].x, balls[0].y, _p.x, _p.y);
                if (_p.air != "") seen = true;
                hint = (seen && _far == 999) ? "DODGED!" : (seen ? "JUMP!" : ((_far < 999) ? "A SNOWBALL IS COMING..." : "YOUR RIVAL HAS PRESENTS TOO..."));
                slow = _far < 999;
                _c.jump_pressed = _far < 58 && _p.air == "";
                if (seen && _far == 999) over(50);
                break;

            case "flee":
                if (array_length(storms) > 0 && storms[0].y > _p.y) seen = true;
                hint = seen ? "IT MISSED YOU!" : ((array_length(storms) > 0) ? "A BLIZZARD: OUT OF ITS WAY!" : "LOOK OUT...");
                if (array_length(storms) > 0) steer(_p, _c, 112);
                if (seen) over(35);
                break;

            case "tail":
                if (_it.face_t > 0) seen = true;
                hint = seen ? "THIS IS WHAT YOUR RIVAL SEES!" : ((_p.dig_t > 0) ? "SNOW IN THE FACE!" : "YOUR RIVAL IS BEHIND YOU...");
                slow = _p.dig_t > 0 || _it.face_t > 0;
                _c.parry = scene_t == 60;
                if (seen && _it.face_t == 0) over(12);
                break;

            case "bump":
                if (_it.hit_t > 0) seen = true;
                hint = seen ? "GOTCHA!" : ((scene_t < 45) ? "SIDE BY SIDE..." : "STEER INTO YOUR RIVAL!");
                slow = _it.hit_t > 0;
                if (scene_t >= 45 && !seen) steer(_p, _c, _it.x, 40);
                if (seen) over(100);
                break;
        }
    };

    /// The other one: it rides straight on, and uses what it has.
    static rival = function(_p, _c)
    {
        if (scene == "dodge" || scene == "flee") _c.tongue = scene_t >= 50;
    };

    /// Snake _p steers over to _x, at no more than _most degrees.
    static steer = function(_p, _c, _x, _most = 34)
    {
        // (Without a key the board turns straight again: that far it still goes to the side.)
        var _on = _p.v * _p.ang * abs(_p.ang) * 0.0067, _to = _x - _p.x - _on;
        if (abs(_to) < 5 || _p.ang * sign(_to) > _most) return;
        if (_to > 0) _c.right = true; else _c.left = true;
    };

    /// Snake _p jumps when what's _at down the scene is near.
    static hop = function(_p, _c, _at)
    {
        var _far = RACETO_Y + _at - _p.y;
        slow = _p.crash_t == 0 && _far < 130 && _far > -100;
        _c.jump_pressed = _p.air == "" && _far < 74 && _far > 40;
    };

    /// Snake _p uses the present it got.
    static open_it = function(_p, _c) { _c.tongue = _p.item >= 0 && _p.item_t == 0; };

    // ---------- Drawing ----------

    /// Fills the window.
    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _me = riders[teacher], _it = riders[1 - teacher], _p = _me;
        // (With snow in its face, the window is what the rival sees.)
        if (scene == "tail" && _it.face_t > 0) _p = _it;
        matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, RACETO_ZOOM, RACETO_ZOOM, 1), _m));
        draw_slope(_p);
        var _cx = _p.cam_x - view_w / 2, _cy = _p.cam_y;
        if (_p == _me)
        {
            if (page == RACETO.JUMP || scene == "ball" || scene == "gust" || scene == "storm") draw_marks(_cx, _cy);
            for (var _i = 0; _i < 2; _i++) if (riders[_i].note_t > 0) hud_text(riders[_i].x - _cx, riders[_i].y - riders[_i].z * 0.7 - _cy + 22, riders[_i].note, 0.42, fa_center, riders[_i].note_col, min(1, riders[_i].note_t / 15));
            for (var _i = 0; _i < array_length(storms); _i++) if (storms[_i].to == teacher && storms[_i].y < _me.y - 60 && (ticks div 6) mod 2 == 0) hud_text(storms[_i].x - _cx, max(storms[_i].y - _cy, RACE_HORIZON + 14), "!", 1, fa_center, make_colour_rgb(120, 215, 255));
        }
        matrix_set(matrix_world, _m);
        if (_p == _me && (page == RACETO.TURN || page == RACETO.DEEP || page == RACETO.FASTER || scene == "gust")) draw_speed(_me);
        if (_me.item >= 0) draw_present(_me);
        if (slow) hud_text(HOWTO_W / 2, HOWTO_H - 15, "SLOW MOTION", 0.28, fa_center, make_colour_rgb(190, 210, 255));
        // (Each scene comes out of the dark. The first one does it by itself.)
        if (at == 0 || scene_t > 10) return;
        draw_set_colour(c_black);
        draw_set_alpha(1 - scene_t / 11);
        draw_rectangle(-1, -1, HOWTO_W + 1, HOWTO_H + 1, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// How fast the snake is, green when that's fast and red when it's slow.
    static draw_speed = function(_p)
    {
        var _col = (_p.v > RACE_BASE + 0.4) ? make_colour_rgb(160, 255, 140) : ((_p.v < RACE_BASE - 0.8) ? make_colour_rgb(255, 130, 120) : c_white);
        hud_text(10, HOWTO_H - 26, string(round(_p.v * 14)) + " KM/H", 0.55, fa_left, _col);
    };

    /// Its present, in a box as in the race.
    static draw_present = function(_p)
    {
        var _x = HOWTO_W - 26, _y = HOWTO_H - 26, _s = 1 + max(0, _p.item_t - 24) * 0.03;
        draw_set_colour(make_colour_rgb(20, 24, 60));
        draw_set_alpha(0.6);
        draw_roundrect(_x - 19, _y - 19, _x + 19, _y + 19, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_sprite_ext(spr_xmas_item, _p.item, _x, _y, _s, _s, 0, c_white, 1);
    };

    /// At what's on the slope: whether to jump it, or what's in it.
    static draw_marks = function(_cx, _cy)
    {
        for (var _i = RACETO_Y div RACE_ROW; _i < (RACETO_Y + 1000) div RACE_ROW; _i++) for (var _k = 0; _k < array_length(rows[_i]); _k++)
        {
            var _o = rows[_i][_k], _x = _o.x - _cx, _y = _o.y - _cy;
            if (_y < RACE_HORIZON + 30 || _o.hit_t > 0) continue;
            if (_o.kind == "gift")
            {
                if (_o.two[teacher] == 0) hud_text(_x, _y - 56, ["SNOWBALL", "SPEED", "BLIZZARD"][_o.item], 0.31, fa_center, [make_colour_rgb(255, 130, 130), make_colour_rgb(255, 225, 90), make_colour_rgb(150, 200, 255)][_o.item]);
                continue;
            }
            // (Under it, where the snake doesn't hide it; and gone once it's there.)
            var _low = _o.kind == "log" || _o.kind == "rock", _p = riders[teacher];
            if (_o.y < _p.y - 4 || (_p.crash_t > 0 && point_distance(_o.x, _o.y, _p.x, _p.y) < 24)) continue;
            if (_low || _o.kind == "pine" || _o.kind == "snowman") draw_mark(_x, _y + 20, _low);
        }
    };

    /// A green tick (_yes: jump it) or a red cross (don't).
    static draw_mark = function(_x, _y, _yes)
    {
        draw_set_colour(make_colour_rgb(20, 16, 40));
        draw_circle(_x, _y, 13, false);
        draw_set_colour(_yes ? make_colour_rgb(60, 180, 70) : make_colour_rgb(224, 50, 60));
        draw_circle(_x, _y, 11, false);
        draw_set_colour(c_white);
        if (_yes)
        {
            draw_line_width(_x - 6, _y, _x - 1.5, _y + 5, 3.4);
            draw_line_width(_x - 2, _y + 5, _x + 6, _y - 5, 3.4);
        }
        else
        {
            draw_line_width(_x - 5, _y - 5, _x + 5, _y + 5, 3.4);
            draw_line_width(_x - 5, _y + 5, _x + 5, _y - 5, 3.4);
        }
    };

    phase = "go";
    t = 1;
    for (var _i = 0; _i < 2; _i++) riders[_i].stuck_t = 0;      // steps it has been slow in the deep snow
    set_up(0);
}
