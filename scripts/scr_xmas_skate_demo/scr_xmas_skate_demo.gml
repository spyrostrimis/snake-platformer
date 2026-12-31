/// ROCKIN' AROUND THE HISS-MAS TREE, HOW TO PLAY: the pages before the skating races (see scr_xmas_howto), for
/// somebody who has never played such a game. The race in their window is the real one (HissSkate), so it always shows the
/// rules, speeds and sizes as they are in scr_xmas_skate; only what happens on the rink is put there by hand, and its two snakes
/// are played by the scripts below. The snake of the player at this PC is the one that shows how it's done.
///
/// Before rink 1 come the pages up to COCOA, before the others only what is new there (the secret hockey match has none). The track of the
/// third one has its own race in the window: HissTrackDemo, at the end.
/// A page has a few short scenes, one after another: scenes_of lists them, set_up sets a scene up, teach and rival say
/// what the two snakes press in it, and over ends it. Where a snake is on the round is told as in the race: 0 is the
/// finish line, in the middle of the near side, and before it it's less than 0.

/// The pages.
enum SKATETO { STEER, LINES, BUMP, ICE, MACHINE, COCOA, PUDDING, SNOW, TRACK, BARS, GIANT }

/// The pages before level _level. _first: player 1's snake; _me: the player whose snake shows it (online: this PC's).
function xmas_skate_howto(_first, _me, _level)
{
    static _turn = { acts: ["left", "right"], label: ["MIDDLE  OUTSIDE"] };
    static _out = { acts: ["jump"], label: ["TAP: GET OUT", "SOONER"] };
    static _all =
    [
        {
            title: "STEER AND TUCK", at: 0,
            text: ["Your snake follows the rink by itself. Left is always to the middle, the shorter way;",
                   "right is to the outside. Tuck to go faster, but not in a bend! First after " + string(xmas_skate_levels()[0].laps) + " laps wins."],
            keys: [_turn, { acts: ["down"], label: ["HOLD: TUCK", "(FASTER)"] }],
        },
        {
            title: "BETWEEN THE RED LINES", at: 0,
            text: ["Beyond them snow dust slows you down. The boards stop you, or knock you over if you're",
                   "fast. And if you land headfirst in a pile of snow, tap jump to get out sooner."],
            keys: [_turn, _out],
        },
        {
            title: "BUMP AND GRAB", at: 0,
            text: ["Steer into your rival to send them sliding. Or get right behind them, and hold the tongue",
                   "key to swing them round behind you. Is your rival behind you? Jump just in time!"],
            keys: [{ acts: ["left", "right"], label: ["BUMP INTO", "YOUR RIVAL"] }, { acts: ["tongue"], label: ["HOLD: GRAB", "YOUR RIVAL"] }, { acts: ["jump"], label: ["DODGE THE", "TONGUE"] }],
        },
        {
            title: "THIN ICE", at: 0,
            text: ["It cracks under the first snake and breaks behind it: look out if you come next!",
                   "Go round the hole, or jump over it. If you fall in, tap jump to get out sooner."],
            keys: [{ acts: ["left", "right"], label: ["GO ROUND", "THE HOLE"] }, { acts: ["jump"], label: ["JUMP OVER IT,", "OR GET OUT"] }],
        },
        {
            title: "THE ICE MACHINE", at: 0,
            text: ["In lap " + string(xmas_skate_levels()[0].machine) + " (lap " + string(xmas_skate_levels()[1].machine) + " on the second rink) it comes in and runs wild. Don't let it hit you!",
                   "But the ice behind it is smooth: skate there, and you're faster."],
            keys: [_turn],
        },
        {
            title: "HOT COCOA", at: 0,
            text: ["The penguins throw hot cocoa onto the ice, and a shadow shows where. Only your tongue",
                   "takes it: skate straight at the mug, and shoot. Then you're fast for a moment!"],
            keys: [{ acts: ["left", "right"], label: ["STRAIGHT AT", "THE MUG"] }, { acts: ["tongue"], label: ["TAKE THE", "COCOA"] }],
        },
        {
            title: "CHRISTMAS PUDDINGS", at: 1,
            text: ["When the carousel spins faster, a pudding flies. Stay out of the ring, or it knocks you",
                   "over! Jump over the custard it leaves: that spins you round, and makes you slower."],
            keys: [{ acts: ["left", "right"], label: ["OUT OF", "THE RING"] }, { acts: ["jump"], label: ["OVER THE", "CUSTARD"] }],
        },
        {
            title: "SNOWBALLS", at: 1,
            text: ["From lap " + string(xmas_skate_levels()[1].kids) + " the children throw snowballs, from the left bend to the finish line. Get out of",
                   "the ring! If one hits you, you can't steer, and you drift to the outer red line."],
            keys: [{ acts: ["left", "right"], label: ["OUT OF", "THE RING"] }],
        },
        {
            title: "UP, OVER AND ROUND", at: 2,
            text: ["This track goes over a bridge, with the penguins under it. Then it splits: left, on the inside,",
                   "is the shorter way, but it's narrow. Don't run into the pile of snow between the two!"],
            keys: [{ acts: ["left", "right"], label: ["INSIDE:", "SHORTER"] }],
        },
        {
            title: "THE CLOSED WAY", at: 2,
            text: ["After the finish line, hold right: that's a much shorter way! But jump over both bars, and stay",
                   "on the ice. If you hit a bar, you fall, and you have to start again from its beginning."],
            keys: [{ acts: ["right"], label: ["HOLD: INTO", "THE CLOSED WAY"] }, { acts: ["jump"], label: ["OVER THE BARS"] }],
        },
        {
            title: "THE SNOWMAN", at: 2,
            text: ["The children build him. Begin lap " + string(GIANT_LAP) + ", and he comes alive, and after you! Get out of the red",
                   "ring before his fist comes down. Under the snow, tap jump " + string(GIANT_TAPS) + " times to get out sooner."],
            keys: [{ acts: ["left", "right"], label: ["OUT OF", "THE RING"] }, { acts: ["jump"], label: ["TAP: GET OUT", "SOONER"] }],
        },
    ];
    var _pages = [], _nos = [];
    for (var _i = 0; _i < array_length(_all); _i++) if (_all[_i].at == _level) { array_push(_pages, _all[_i]); array_push(_nos, _i); }
    return new HissHowTo("ROCKIN' AROUND THE HISS-MAS TREE", _pages, method({ first: _first, me: _me, nos: _nos, level: _level }, function(_page) { return (nos[_page] >= SKATETO.TRACK) ? new HissTrackDemo(first, me, nos[_page], level) : new HissSkateDemo(first, me, nos[_page], level); }));
}

/// The race in the window of page _page (a SKATETO), on the rink of level _level.
function HissSkateDemo(_first, _me, _page, _level) : HissSkate(_first, _level) constructor
{
    page = _page;
    teacher = _me;              // the snake that shows it; the other one is its rival
    mirrored = false;           // (left is left for both players)
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    lit = { left: 0, right: 0, down: 0, jump: 0, tongue: 0, parry: 0 };
    rules = variable_clone(rules);      // (the children come when a scene says so)
    ticks = 0;                  // steps, counting those left out in slow motion
    scene_no = 0;
    scene = "";                 // ... its name
    scene_t = 0;                // ... and steps since it began
    close_t = -1;               // steps until it's over, once all was shown
    slow = false;               // slow motion
    seen = false;               // what the scene is about has happened
    it_r = SKATE_MID;           // how far from the middle the rival skates
    fall_to = undefined;        // where a pudding or a snowball comes down: [how far along the round, how far from the middle]
    zoom = 1;                   // the camera: how big (1: as the rink's picture), where it looks, and what it wants
    cam_x = 0;
    cam_y = 0;
    zoom_to = 1;
    cam_to = undefined;         // a place in the picture; undefined: the snake

    label = function(_pid) { return (_pid != teacher) ? "RIVAL" : ((scene == "round") ? "" : "YOU"); };    // (there the arrows are in the way)
    key_set = function(_pid) { return ""; };            // (the keys are beside the window)
    sound = function(_name) { if (!quiet) obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!quiet) xmas_sfx(_name); };
    music = function(_pitch) {};
    award = function(_who) {};
    check_laps = function() {};
    snow_aim = function(_time) { return undefined; };   // (the scenes throw the snowballs)
    /// The pudding comes down where the scene wants it.
    throw_pudding = function()
    {
        var _a = fair.hold[0] * 60 - fair.turn, _x = dcos(_a) * 53 * size, _y = dsin(_a) * 20 * size, _z = 44 * size, _to = place(fall_to[0], fall_to[1]);
        fair.hold = [];
        array_push(puddings, { x: _x, y: _y, z: _z, from_x: _x, from_y: _y, from_z: _z, to_x: _to[0], to_y: _to[1], fly: 0, age: 0, flip: 1 });
        sound("throw_");
        chime("whizz");
    };

    controls = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, tongue: false, tongue_held: false };
        if (_p.pid != teacher) { rival(_p, _c); return _c; }
        teach(_p, _c);
        if (_c.left) lit.left = 4;
        if (_c.right) lit.right = 4;
        if (_c.down) lit.down = 3;
        if (_c.jump_pressed) lit.jump = (_p.state == "out") ? 5 : 16;
        if (_c.tongue) lit.tongue = 16;
        if (_c.tongue_held) lit.tongue = max(lit.tongue, 3);
        return _c;
    };

    race_step = step;
    step = function()
    {
        // (In slow motion every other step is left out.)
        ticks++;
        if (slow && ticks mod 2 == 0) return;
        var _names = ["left", "right", "down", "jump", "tongue"];
        for (var _i = 0; _i < 5; _i++) if (lit[$ _names[_i]] > 0) lit[$ _names[_i]]--;
        scene_t++;
        // (Nothing comes by itself.)
        ice_t = 999;
        cocoa_t = 999;
        fair.pud_t = 999;
        kids.cd = 999;
        race_step();
        look_on(0.1);
        if (close_t > 0) close_t--;
        // (The last number is only in case something didn't happen.)
        if (close_t != 0 && scene_t < 700) return;
        if (scene_no + 1 < array_length(scenes_of())) set_up(scene_no + 1); else done = true;
    };

    // ---------- The scenes ----------

    /// The scenes of this page.
    static scenes_of = function()
    {
        static _all = [["round", "inner", "tuck", "wide", "free"], ["dust", "boards", "crash", "pile"], ["bump", "grab", "dodge"], ["sink", "past", "over"],
                       ["loose", "hurt", "smooth"], ["body", "lick"], ["knock", "ring", "slip", "hop"], ["hit", "miss"]];
        return _all[page];
    };

    /// Sets scene _no up.
    static set_up = function(_no)
    {
        scene_no = _no;
        scene = scenes_of()[_no];
        scene_t = 0;
        close_t = -1;
        slow = false;
        seen = false;
        hint = "";
        vain = "";
        long_t = 0;
        fall_to = undefined;
        shake = 0;
        mugs = [];
        holes = [];
        puddings = [];
        balloons = [];
        snows = [];
        shine = [];
        marks = [];
        bits = [];
        cheer = [0, 0];
        cards.t = 0;
        machine.state = "off";
        man.on = false;
        fair.wind = 0;
        fair.hold = [];
        kids.go = 0;
        kids.wind = 0;
        zoom_to = 0.85;
        cam_to = undefined;
        var _me = snakes[teacher], _it = snakes[1 - teacher];
        switch (scene)
        {
            case "round":
                zoom_to = 0.62;
                put(_me, -200, SKATE_MID);
                away(_it);
                break;
            case "inner":
                zoom_to = 0.72;
                cam_to = [760, 330];
                put(_me, 120, 170);
                put(_it, 120, 252);
                break;
            case "tuck":
                put(_me, -330, 186);
                put(_it, -330, 244);
                break;
            case "wide":
            case "free":
                put(_me, -110, 230, SKATE_TUCK);
                away(_it);
                break;

            case "dust":
                put(_me, -230, 236);
                away(_it);
                break;
            case "boards":
                put(_me, -190, 226);
                away(_it);
                break;
            case "crash":
                put(_me, -230, 218, SKATE_BOOST);
                _me.boost_t = SKATE_COCOA;
                away(_it);
                break;
            case "pile":
                piles = [];
                add_pile(20, 1);
                put(_me, -300, 240);
                away(_it);
                break;

            case "bump":
                put(_me, -250, 176);
                put(_it, -236, 226);
                break;
            case "grab":
                put(_me, -440, SKATE_MID);
                put(_it, -345, SKATE_MID);
                break;
            case "dodge":
                put(_me, -345, SKATE_MID);
                put(_it, -440, SKATE_MID);
                break;

            case "sink":
                put(_me, -370, SKATE_MID);
                put(_it, -150, SKATE_MID);
                hole(-10, SKATE_MID, 0);
                cam_to = [410, 400];
                break;
            case "past":
                put(_me, -260, SKATE_MID);
                away(_it);
                hole(20, SKATE_MID, 2);
                break;
            case "over":
                put(_me, -260, SKATE_MID);
                away(_it);
                hole(30, SKATE_MID, 2);
                break;

            case "loose":
                // (It leaves both alone for now.)
                zoom_to = 0.8;
                cam_to = [440, 250];
                put(_me, -60, 190);
                put(_it, -110, 240);
                _me.safe_t = 9999;
                _it.safe_t = 9999;
                machine.state = "in";
                machine.t = 6;
                man.on = true;
                man.slip_t = 0;
                break;
            case "hurt":
                put(_me, -260, SKATE_MID);
                away(_it);
                wild_at(190, SKATE_MID, 180, "amok");
                man.p = 260;
                man.pace = -3;
                break;
            case "smooth":
                put(_me, -90, 206);
                put(_it, -60, 260);
                wild_at(170, 206, 0, "leave");
                man.on = false;
                for (var _p = -120; _p < 170; _p += 23) { var _q = place(_p, 206); array_push(shine, { x: _q[0], y: _q[1], life: 420 }); }
                break;

            case "body":
                zoom_to = 0.5;
                cam_to = [430, 300];
                put(_me, -500, 208);
                away(_it);
                mug(40, 208, 75);
                break;
            case "lick":
                put(_me, -330, 200);
                put(_it, -330, 252);
                mug(-20, 200, 0);
                break;

            case "knock":
            case "ring":
                zoom_to = 0.68;
                put(_me, 30 - SKATE_BASE * 128, SKATE_MID);
                away(_it);
                fall_to = [30, SKATE_MID];
                fair.hold = [round((190 + fair.turn) / 60) mod 6];
                fair.wind = 75;
                fair.spin = 2.5;
                chime("jingle");
                break;
            case "slip":
            case "hop":
                put(_me, -260, SKATE_MID);
                away(_it);
                custard(20, SKATE_MID);
                break;

            case "hit":
                zoom_to = 0.68;
                rules.kids = 1;
                kids.go = 0.02;
                put(_me, -40 - SKATE_BASE * 158, 222);
                away(_it);
                fall_to = [-40, 222];
                break;
            case "miss":
                zoom_to = 0.68;
                rules.kids = 1;
                kids.go = 1;
                put(_me, -40 - SKATE_BASE * 108, 204);
                away(_it);
                fall_to = [-40, 204];
                break;
        }
        it_r = spot(_it.x, _it.y).r;
        zoom = zoom_to;
        look_on(1);
    };

    /// Snake _p is _along the round, _r from the middle, skating on at speed _v, with nothing going on.
    static put = function(_p, _along, _r, _v = SKATE_BASE)
    {
        static _none = ["z", "vz", "draft", "knock_t", "slip", "slip_t", "slip_v", "spin", "rail_t", "safe_t", "buffer", "blink", "cold_t", "boost_t", "lick_t", "lick_cd", "tired_t", "tow_t", "note_t", "out_t", "steer"];
        for (var _i = 0; _i < array_length(_none); _i++) _p[$ _none[_i]] = 0;
        var _at = place(_along, _r);
        _p.x = _at[0];
        _p.y = _at[1];
        _p.h = _at[2];
        _p.pace = _v;
        _p.vx = dcos(_p.h) * _v;
        _p.vy = dsin(_p.h) * _v;
        _p.p = spot(_p.x, _p.y).p;
        _p.dist = _along;
        _p.state = "skate";
        _p.how = "";
        _p.tuck = _v == SKATE_TUCK;
        _p.dust = false;
        _p.goo = false;
        _p.fast = false;
        _p.old_x = _p.x;
        _p.old_y = _p.y;
        if (abs(_p.vx) > 0.6) _p.face = sign(_p.vx);
        for (var _k = 0; _k < array_length(_p.segs); _k++)
        {
            var _s = place(_along - (_k + 1) * 13 * SKATE_MID / _r, _r);
            _p.segs[_k] = [_s[0], _s[1], 0];
        }
    };

    /// Snake _p isn't needed: it skates on the other side of the rink. (No farther on, so nobody is in anybody's wind.)
    static away = function(_p)
    {
        put(_p, snakes[1 - _p.pid].dist + SKATE_LAP / 2, SKATE_MID);
        _p.dist = snakes[1 - _p.pid].dist;
    };

    /// Thin ice, or a hole: _look as in new_ice.
    static hole = function(_along, _r, _look)
    {
        var _at = place(_along, _r);
        array_push(holes, { x: _at[0], y: _at[1], look: _look, was: 0, who: 0, age: 100, stay: 9999 });
    };

    /// A mug of cocoa, on the ice or still _fly steps from there.
    static mug = function(_along, _r, _fly)
    {
        var _at = place(_along, _r), _from = 0;
        for (var _i = 0; _i < array_length(seats); _i++) if (abs(seats[_i].x - 480) < abs(seats[_from].x - 480)) _from = _i;
        array_push(mugs, { x: _at[0], y: _at[1], fly: _fly, from: _from, age: 0 });
        if (_fly > 0) sound("throw_");
    };

    /// A puddle of custard.
    static custard = function(_along, _r)
    {
        var _at = place(_along, _r);
        array_push(puddings, { x: _at[0], y: _at[1], z: 0, from_x: _at[0], from_y: _at[1], from_z: 0, to_x: _at[0], to_y: _at[1], fly: SKATE_PUD_FLY, age: 60, flip: 1 });
    };

    /// The ice machine, going _dir without swerving, and its penguin.
    static wild_at = function(_along, _r, _dir, _state)
    {
        var _at = place(_along, _r), _m = machine;
        _m.x = _at[0];
        _m.y = _at[1];
        _m.z = 0;
        _m.dir = _dir;
        _m.pace = SKATE_MACHINE;
        _m.state = _state;
        _m.t = 0;
        _m.turn = 0;
        _m.turn_t = 9999;
        _m.face = (_dir == 0) ? 1 : -1;
        man.on = true;
        man.r = _r;
        man.slip_t = 0;
        man.note_t = 0;
    };

    /// All was shown: the scene ends in _n steps.
    static over = function(_n) { if (close_t < 0) close_t = _n; };

    // ---------- What the two do ----------

    /// The snake that shows how it's done: what it presses now goes in _c.
    static teach = function(_p, _c)
    {
        var _it = snakes[1 - teacher], _d = _p.dist;
        switch (scene)
        {
            case "round":
                if (_d < -70) { hint = "YOUR SNAKE FOLLOWS THE RINK BY ITSELF"; break; }
                if (_d < 780) { hint = (_d < 230) ? "LEFT: TO THE MIDDLE" : "... THE SHORTER WAY ROUND"; glide(_p, _c, 168); }
                else if (_d < 1210) { hint = "RIGHT: TO THE OUTSIDE"; glide(_p, _c, 254); }
                else { hint = "LEFT IS ALWAYS TO THE MIDDLE"; glide(_p, _c, 168); }
                if (_d > 1660) over(1);
                break;

            case "inner":
                hint = (_d < 500) ? "WHO GETS ROUND THE BEND FIRST?" : "THE INSIDE IS THE SHORTER WAY!";
                glide(_p, _c, 168);
                if (_d > 960) over(1);
                break;

            case "tuck":
                hint = (_d < -190) ? "THE SAME SPEED..." : "HOLD THE TUCK KEY: FASTER!";
                if (_d < -190) glide(_p, _c, 186);
                _c.down = _d >= -190;
                if (_d > 290) over(1);
                break;

            case "wide":
                // (Both snakes steer to the middle from the same place; the tucked one gets there much later.)
                hint = (_d < 260) ? "TUCKED INTO THE BEND..." : "... YOU HARDLY TURN!";
                _c.down = true;
                if (_d > 235) _c.left = true;
                if (_d > 520) over(1);
                break;

            case "free":
                hint = (_d < 150) ? "LET GO OF IT BEFORE THE BEND..." : "... AND YOU TURN!";
                _c.down = _d < 130;
                if (_d > 235) glide(_p, _c, 168);
                if (_d > 560) over(1);
                break;

            case "dust":
                if (_p.dust && _p.pace < SKATE_BASE * 0.5 && ++long_t > 55) seen = true;
                hint = seen ? (_p.dust ? "BACK BETWEEN THE LINES!" : "FAST AGAIN!") : (_p.dust ? "SNOW DUST: SO SLOW!" : "OVER THE RED LINE...");
                glide(_p, _c, seen ? 222 : 284);
                if (seen && !_p.dust) over(75);
                break;

            case "boards":
                if (_p.rail_t > 0) seen = true;
                hint = seen ? "THE BOARDS STOP YOU!" : "INTO THE BOARDS...";
                if (!seen) _c.right = scene_t > 25; else if (_p.rail_t < 12) glide(_p, _c, 226);
                if (seen) over(105);
                break;

            case "crash":
                if (_p.state == "out") seen = true;
                hint = seen ? "FAST, THEY KNOCK YOU OVER!" : "AND WITH HOT COCOA?";
                if (!seen) _c.right = scene_t > 25;
                if (seen) over(85);
                break;

            case "pile":
                if (_p.state == "out") seen = true;
                hint = !seen ? "SNOW ON THE RAILING..." : (tap(_p, _c) ? "TAP JUMP TO GET OUT!" : (stuck(_p) ? "HEADFIRST!" : "... AND ON YOU GO!"));
                if (!seen) glide(_p, _c, (_d < -120) ? 240 : 292); else if (_p.state == "skate") { glide(_p, _c, 226); over(55); }
                break;

            case "bump":
                if (_it.knock_t > 0 || _it.state == "out") seen = true;
                hint = seen ? "GOTCHA!" : ((_d < -90) ? "SIDE BY SIDE..." : "STEER INTO YOUR RIVAL!");
                slow = !seen && _d > -60;
                if (!seen) { if (_d < -90) glide(_p, _c, 176); else _c.right = true; }
                else glide(_p, _c, 190);
                if (seen) over(110);
                break;

            case "grab":
                // (It shoots, holds, and lets go again.)
                if (_p.tow_t > 0) long_t = _p.tow_t; else if (long_t > 0) seen = true;
                hint = seen ? "LET GO: NOW YOU'RE IN FRONT!" : ((_p.tow_t == 0) ? "RIGHT BEHIND YOUR RIVAL..." : ((_p.tow_t < SKATE_WRAP + 6) ? "HOLD THE TONGUE KEY..." : "... AND YOU SWING THEM ROUND!"));
                _c.tongue = scene_t == 45;
                _c.tongue_held = scene_t >= 45 && !seen && _p.tow_t < 105;
                glide(_p, _c, SKATE_MID);
                if (seen) over(80);
                break;

            case "dodge":
                if (_it.lick_t > 0) seen = true;
                hint = (_p.z > 0 || seen) ? ((seen && _it.lick_t == 0) ? "MISSED YOU!" : "JUMP!") : "YOUR RIVAL IS RIGHT BEHIND YOU...";
                slow = scene_t > 40 && scene_t < 92;
                _c.jump_pressed = scene_t == 56;
                if (_p.z <= 0) glide(_p, _c, SKATE_MID);
                if (seen && _it.lick_t == 0) over(65);
                break;

            case "sink":
                if (_p.state == "out") seen = true;
                hint = seen ? (tap(_p, _c) ? "TAP JUMP TO GET OUT!" : (stuck(_p) ? "SPLASH!" : "BRRR!")) : ["THIN ICE...", "IT CRACKS UNDER THE FIRST SNAKE...", "... AND BREAKS BEHIND IT!", ""][holes[0].look];
                slow = !seen && _it.dist > -60;
                if (!seen || _p.state == "skate") glide(_p, _c, SKATE_MID);
                if (_p.state == "skate" && seen) { cam_to = undefined; over(45); }
                break;

            case "past":
                hint = (_d < 60) ? "A HOLE: GO ROUND IT..." : "... LIKE THIS...";
                glide(_p, _c, (_d < 40) ? 166 : SKATE_MID);
                if (_d > 170) over(1);
                break;

            case "over":
                if (_p.z > 0) seen = true;
                hint = seen ? "... OR JUMP OVER IT!" : "OR...";
                slow = seen && _p.z > 0;
                _c.jump_pressed = !seen && _d > -50;
                if (_p.z <= 0) glide(_p, _c, SKATE_MID);
                if (seen && _p.z <= 0) over(50);
                break;

            case "loose":
                hint = (machine.state == "in") ? "HERE COMES THE ICE MACHINE..." : "... AND IT RUNS WILD!";
                glide(_p, _c, 190);
                if (machine.state == "amok") { var _a = at(machine.x, machine.y); cam_to = [_a[0], _a[1] + 20]; over(170); }
                break;

            case "hurt":
                if (_p.knock_t > 0) seen = true;
                hint = seen ? "OUCH! STAY AWAY FROM IT!" : "LOOK OUT...";
                slow = !seen && machine.x - _p.x < 170;
                // (Straight at the snake.)
                if (!seen) { glide(_p, _c, SKATE_MID); machine.dir = darctan2(_p.y - machine.y, _p.x - machine.x); }
                if (seen) over(80);
                break;

            case "smooth":
                hint = (_d < 170) ? "THE ICE BEHIND IT IS SMOOTH..." : "... AND YOU'RE FASTER ON IT!";
                glide(_p, _c, 208);
                if (_d > 760) over(1);
                break;

            case "body":
                if (array_length(mugs) > 0 && mugs[0].fly <= 0 && zoom_to == 0.5) { zoom_to = 0.8; cam_to = undefined; }
                hint = (_d < 0) ? ((array_length(mugs) > 0 && mugs[0].fly > 0) ? "THE PENGUINS THROW HOT COCOA" : "WHO WANTS SOME?") : "YOUR BODY DOESN'T TAKE IT...";
                glide(_p, _c, 208);
                slow = _d > 0 && _d < 110;
                if (_d > 190) over(1);
                break;

            case "lick":
                if (_p.boost_t > 0) seen = true;
                hint = seen ? "HOT COCOA: FAST!" : ((_d < -130) ? "STRAIGHT AT IT..." : "SHOOT YOUR TONGUE!");
                slow = !seen && _d > -130;
                _c.tongue = !seen && _d > -84 && _p.lick_t == 0;
                glide(_p, _c, 200);
                if (seen) over(100);
                break;

            case "knock":
            case "ring":
                var _on = array_length(puddings) > 0, _ring = _on && puddings[0].fly < SKATE_PUD_FLY;
                if (_p.state == "out" || (_on && !_ring)) seen = true;
                if (!seen) hint = !_on ? "THE CAROUSEL SPINS FASTER..." : ((scene == "knock") ? "A RING: IT COMES DOWN THERE!" : "OUT OF THE RING!");
                else hint = (scene == "knock") ? "OUCH!" : "MISSED YOU!";
                if (scene == "knock") slow = _ring && puddings[0].fly > 44;
                if (_p.state == "skate") glide(_p, _c, (scene == "ring" && _on) ? 178 : SKATE_MID);
                if (seen) over((scene == "knock") ? 80 : 60);
                break;

            case "slip":
                if (_p.slip_t > 0) seen = true;
                hint = seen ? "IT SPINS YOU ROUND: SO SLOW!" : "INTO THE CUSTARD...";
                if (!seen) glide(_p, _c, SKATE_MID);
                if (seen) over(105);
                break;

            case "hop":
                if (_p.z > 0) seen = true;
                hint = seen ? "JUMP OVER IT!" : "CUSTARD...";
                slow = seen && _p.z > 0;
                _c.jump_pressed = !seen && _d > -62;
                if (_p.z <= 0) glide(_p, _c, SKATE_MID);
                if (seen && _p.z <= 0) over(45);
                break;

            case "hit":
            case "miss":
                // (A child lifts a snowball, and throws it to where the snake will be.)
                var _at = (scene == "hit") ? 92 : 42;
                if (scene_t == _at) { kids.who = 1; kids.wind = SKATE_BALL_WIND; }
                if (scene_t == _at + SKATE_BALL_WIND) throw_snow();
                if (_p.slip == 2 || (scene_t > _at + SKATE_BALL_WIND && array_length(snows) == 0)) seen = true;
                if (scene == "hit")
                {
                    hint = !seen ? ((array_length(snows) > 0) ? "A RING: IT COMES DOWN THERE!" : "THE CHILDREN COME TO THE FENCE...") : ((_p.slip_t > 0) ? "YOU CAN'T STEER: YOU DRIFT OUT!" : "PHEW!");
                    vain = (_p.slip_t > 0) ? "left" : "";
                    if (_p.slip_t > 0) _c.left = (scene_t div 9) mod 2 == 0; else glide(_p, _c, 222);
                    if (seen && _p.slip_t == 0) over(30);
                }
                else
                {
                    hint = seen ? "MISSED YOU!" : ((array_length(snows) > 0) ? "OUT OF THE RING!" : "ANOTHER ONE...");
                    glide(_p, _c, (array_length(snows) > 0 || seen) ? 262 : 204);
                    if (seen) over(60);
                }
                break;
        }
    };

    /// The other one: it skates its way, and grabs when it's its turn.
    static rival = function(_p, _c)
    {
        if (scene == "dodge") _c.tongue = scene_t == 61;
        glide(_p, _c, it_r);
    };

    /// Snake _p steers so that it skates _r from the middle.
    static glide = function(_p, _c, _r)
    {
        if (_p.state != "skate" || _p.knock_t > 0) return;
        var _sp = spot(_p.x, _p.y), _way = angle_difference(darctan2(_p.vy, _p.vx), _sp.ang), _off = _r - _sp.r - dsin(_way) * _p.pace * 13;
        if (abs(_off) < 7) return;
        if (_off > 0) _c.right = true; else _c.left = true;
    };

    /// True until snake _p, on its way into the snow or the lake or in there, hops out.
    static stuck = function(_p) { return _p.state == "out" && _p.out_t < _p.fly + _p.stuck; };

    /// Snake _p, stuck somewhere, taps Jump. False if it isn't (or only just).
    static tap = function(_p, _c)
    {
        if (!stuck(_p) || _p.out_t < _p.fly + 12) return false;
        _c.jump_pressed = scene_t mod 11 == 0;
        return true;
    };

    /// A child throws a snowball to where the scene wants it.
    static throw_snow = function()
    {
        var _from = kid_at(kids.who), _to = place(fall_to[0], fall_to[1]);
        array_push(snows, { x: _from[0], y: _from[1], z: 26, from_x: _from[0], from_y: _from[1], from_z: 26, to_x: _to[0], to_y: _to[1], fly: 0 });
        sound("throw_");
    };

    // ---------- Drawing ----------

    /// The camera goes on to where it should look, by _much of the way.
    static look_on = function(_much)
    {
        var _to = cam_to;
        if (_to == undefined)
        {
            var _p = snakes[teacher], _a = at(_p.x + _p.vx * 10, _p.y + _p.vy * 6);
            _to = [_a[0], _a[1] - 14];
        }
        zoom = lerp(zoom, zoom_to, _much * 0.6);
        if (_much == 1) zoom = zoom_to;
        var _w = HOWTO_W / 2 / zoom, _h = HOWTO_H / 2 / zoom;
        cam_x = clamp(lerp(cam_x, _to[0], _much), _w, SKATE_W - _w);
        cam_y = clamp(lerp(cam_y, _to[1], _much), _h, SKATE_H - _h);
    };

    /// Fills the window.
    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _me = snakes[teacher], _j = shake * 0.1;
        draw_clear(make_colour_rgb(28, 24, 76));
        matrix_set(matrix_world, matrix_multiply(matrix_build(HOWTO_W / 2 - cam_x * zoom + random_range(-_j, _j), HOWTO_H / 2 - cam_y * zoom + random_range(-_j, _j), 0, 0, 0, 0, zoom, zoom, 1), _m));
        draw_rink();
        if (scene == "round") draw_ways(_me);
        matrix_set(matrix_world, _m);
        if (array_contains(["tuck", "wide", "free", "dust", "boards", "crash", "smooth", "lick", "slip"], scene)) draw_speed(_me);
        if (slow) hud_text(HOWTO_W / 2, HOWTO_H - 15, "SLOW MOTION", 0.28, fa_center, make_colour_rgb(190, 210, 255));
        // (Each scene comes out of the dark. The first one does it by itself.)
        if (scene_no == 0 || scene_t > 10) return;
        draw_set_colour(c_black);
        draw_set_alpha(1 - scene_t / 11);
        draw_rectangle(-1, -1, HOWTO_W + 1, HOWTO_H + 1, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// How fast the snake is, green when that's fast and red when it's slow.
    static draw_speed = function(_p)
    {
        var _v = (_p.state == "skate") ? _p.pace : 0;
        var _col = (_v > SKATE_BASE + 0.25) ? make_colour_rgb(160, 255, 140) : ((_v < SKATE_BASE - 0.6) ? make_colour_rgb(255, 130, 120) : c_white);
        hud_text(10, HOWTO_H - 26, string(round(_v * 10)) + " KM/H", 0.55, fa_left, _col);
    };

    /// Beside snake _p, which way Left and Right go: an arrow each, golden while it's pressed.
    static draw_ways = function(_p)
    {
        var _sp = spot(_p.x, _p.y);
        for (var _i = 0; _i < 2; _i++)
        {
            var _side = _i * 2 - 1, _q1 = place(_sp.p + 6, _sp.r + _side * 30), _q2 = place(_sp.p + 6, _sp.r + _side * 58), _a = at(_q1[0], _q1[1]), _b = at(_q2[0], _q2[1]);
            var _d = max(1, point_distance(_a[0], _a[1], _b[0], _b[1])), _ux = (_b[0] - _a[0]) / _d, _uy = (_b[1] - _a[1]) / _d, _on = lit[$ (_i == 0) ? "left" : "right"] > 0, _s = _on ? 1.25 : 1;
            for (var _l = 0; _l < 2; _l++)
            {
                var _w = (_l == 0) ? 3 : 0;
                draw_set_colour((_l == 0) ? make_colour_rgb(20, 16, 50) : (_on ? make_colour_rgb(255, 216, 60) : make_colour_rgb(150, 164, 210)));
                draw_line_width(_a[0], _a[1], _b[0], _b[1], (6 + _w) * _s);
                draw_triangle(_b[0] + _ux * (13 + _w) * _s, _b[1] + _uy * (13 + _w) * _s, _b[0] - _uy * (10 + _w) * _s - _ux * _w, _b[1] + _ux * (10 + _w) * _s - _uy * _w, _b[0] + _uy * (10 + _w) * _s - _ux * _w, _b[1] - _ux * (10 + _w) * _s - _uy * _w, false);
            }
            draw_set_colour(c_white);
            hud_text(_b[0] + _ux * 40, _b[1] + _uy * 26 - 9, (_i == 0) ? "LEFT" : "RIGHT", 0.5 * _s, fa_center, _on ? make_colour_rgb(255, 216, 60) : make_colour_rgb(200, 212, 245));
        }
    };

    phase = "go";
    t = 1;
    long_t = 0;                 // steps something has gone on (see teach)
    set_up(0);
}

/// The same for the pages of the third level, on its track (scr_xmas_skate_track). (What does the same as in HissSkateDemo has its name.)
function HissTrackDemo(_first, _me, _page, _level) : HissTrack(_first, _level) constructor
{
    page = _page;
    teacher = _me;
    mirrored = false;
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    lit = { left: 0, right: 0, down: 0, jump: 0, tongue: 0, parry: 0 };
    ticks = 0;
    scene_no = 0;
    scene = "";
    scene_t = 0;
    close_t = -1;
    slow = false;
    seen = false;
    zoom = 1;
    zoom_to = 1;
    cam_x = 0;
    cam_y = 0;
    cam_to = undefined;

    label = function(_pid) { return (_pid != teacher) ? "RIVAL" : "YOU"; };
    key_set = function(_pid) { return ""; };
    sound = function(_name) { if (!quiet) obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!quiet) xmas_sfx(_name); };
    music = function(_pitch) {};
    award = function(_who) {};
    check_laps = function() {};
    snow_aim = function(_time) { return undefined; };

    controls = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, tongue: false, tongue_held: false };
        if (_p.pid != teacher) { follow(_p, _c, 1); return _c; }
        teach(_p, _c);
        if (_c.left) lit.left = 4;
        if (_c.right) lit.right = 4;
        if (_c.jump_pressed) lit.jump = (_p.state == "out") ? 5 : 16;
        return _c;
    };

    race_step = step;
    step = function()
    {
        ticks++;
        if (slow && ticks mod 2 == 0) return;
        if (lit.left > 0) lit.left--;
        if (lit.right > 0) lit.right--;
        if (lit.jump > 0) lit.jump--;
        scene_t++;
        ice_t = 999;
        cocoa_t = 999;
        kids.cd = 999;
        giant.cd = 999;
        race_step();
        look_on(0.1);
        if (close_t > 0) close_t--;
        if (close_t != 0 && scene_t < 800) return;
        if (scene_no + 1 < array_length(scenes_of())) set_up(scene_no + 1); else done = true;
    };

    // ---------- The scenes ----------

    static scenes_of = function()
    {
        static _all = [["bridge", "split"], ["over", "hit"], ["punch", "dodge"]];
        return _all[page - SKATETO.TRACK];
    };

    static set_up = function(_no)
    {
        scene_no = _no;
        scene = scenes_of()[_no];
        scene_t = 0;
        close_t = -1;
        slow = false;
        seen = false;
        hint = "";
        shake = 0;
        holes = [];
        snows = [];
        marks = [];
        bits = [];
        cheer = [0, 0];
        cards.t = 0;
        short.want = [0, 0];
        short.hit = [0, 0];
        zoom_to = 0.72;
        cam_to = undefined;
        // (The snowman stands there from the start on his own page, and is alive.)
        var _alive = page == SKATETO.GIANT, _me = snakes[teacher], _it = snakes[1 - teacher];
        giant.awake = _alive;
        giant.wake = _alive ? 1 : 0;
        giant.state = "wait";
        giant.t = 0;
        giant.glee = 0;
        giant.taps = [0, 0];
        switch (scene)
        {
            case "bridge":
                zoom_to = 0.42;
                put(_me, 1440, SKATE_MID - 26);
                put(_it, 1400, SKATE_MID + 26);
                break;
            case "split":
                put(_me, 2420, SKATE_MID - 26);
                put(_it, 2420, SKATE_MID + 26);
                break;
            case "over":
                zoom_to = 0.6;
                put(_me, -80, SKATE_MID + 24);
                put(_it, -80, SKATE_MID - 28);
                break;
            case "hit":
                zoom_to = 0.6;
                put(_me, -80, SKATE_MID);
                put(_it, lap_long / 2, SKATE_MID);
                break;
            case "punch":
            case "dodge":
                zoom_to = 0.62;
                put(_me, 3 * lap_long + giant.from - 170, SKATE_MID);
                put(_it, 2 * lap_long + 1500, SKATE_MID);
                break;
        }
        zoom = zoom_to;
        look_on(1);
    };

    static put = function(_p, _along, _r)
    {
        static _none = ["z", "vz", "draft", "knock_t", "slip", "slip_t", "slip_v", "spin", "rail_t", "safe_t", "buffer", "blink", "cold_t", "boost_t", "lick_t", "lick_cd", "tired_t", "tow_t", "note_t", "out_t", "steer"];
        for (var _i = 0; _i < array_length(_none); _i++) _p[$ _none[_i]] = 0;
        var _at = place(_along, _r);
        _p.x = _at[0];
        _p.y = _at[1];
        _p.h = _at[2];
        _p.pace = SKATE_BASE;
        _p.vx = dcos(_p.h) * SKATE_BASE;
        _p.vy = dsin(_p.h) * SKATE_BASE;
        _p.p = spot(_p.x, _p.y).p;
        _p.dist = _along;
        _p.state = "skate";
        _p.how = "";
        _p.tuck = false;
        _p.dust = false;
        _p.goo = false;
        _p.fast = false;
        _p.old_x = _p.x;
        _p.old_y = _p.y;
        if (abs(_p.vx) > 0.6) _p.face = sign(_p.vx);
        for (var _k = 0; _k < array_length(_p.segs); _k++) { var _s = place(_along - (_k + 1) * 13, _r); _p.segs[_k] = [_s[0], _s[1], 0]; }
    };

    static over = function(_n) { if (close_t < 0) close_t = _n; };
    static stuck = function(_p) { return _p.state == "out" && _p.out_t < _p.fly + _p.stuck; };
    static tap = function(_p, _c)
    {
        if (!stuck(_p) || _p.out_t < _p.fly + 12) return false;
        _c.jump_pressed = scene_t mod 11 == 0;
        return true;
    };

    // ---------- What the two do ----------

    /// Snake _p steers to the place (_x, _y).
    static head_for = function(_p, _c, _x, _y)
    {
        if (_p.state != "skate" || _p.knock_t > 0) return;
        var _d = angle_difference(darctan2(_y - _p.y, _x - _p.x), _p.h);
        if (_d < -5) _c.left = true; else if (_d > 5) _c.right = true;
    };

    /// Snake _p follows the track, _out from its middle (-1: the inner red line, 1: the outer one, about); where that splits, it takes the way on that side.
    static follow = function(_p, _c, _out)
    {
        var _q = (along(spot(_p.x, _p.y).p) + 65) mod lap_long, _l = look(_q), _side = _out * 14;
        if (_q > line.split1 * line.step && _q < line.split2 * line.step) _side = (_out > 0) ? (_l.w - _l.up) / 2 : (_l.low - _l.w) / 2;
        head_for(_p, _c, _l.x - dsin(_l.ang) * _side, _l.y + dcos(_l.ang) * _side);
    };

    /// Snake _p takes the closed way. How far along it it is (less than 0: not there yet).
    static cut = function(_p, _c)
    {
        var _q = beside_short(_p.x, _p.y).q, _to = short.at[clamp(short.i1 + round((_q + 60) / 5), 0, array_length(short.at) - 1)];
        if (_q > short.bars[1] + 30 || spot(_p.x, _p.y).p < short.from - 130) follow(_p, _c, 0); else head_for(_p, _c, _to.x, _to.y);
        if (_p.p < SHORT_P / 2 && _q < 20 && _q > -110) _c.right = true;
        return _q;
    };

    static teach = function(_p, _c)
    {
        var _d = _p.dist, _g = giant;
        switch (scene)
        {
            case "bridge":
                hint = (_d < 1700) ? "UP THE RAMP..." : ((_d < 2150) ? "... OVER THE PENGUINS..." : "... AND DOWN AGAIN");
                follow(_p, _c, -1);
                if (_d > 2420) over(1);
                break;

            case "split":
                hint = (_d < 2660) ? "NOW IT SPLITS" : ((_d < 3080) ? "THE INNER WAY IS NARROW..." : "... BUT SHORTER!");
                follow(_p, _c, -1);
                if (_d > 3260) over(1);
                break;

            case "over":
            case "hit":
                var _q = cut(_p, _c), _in = _p.p > SHORT_P / 2, _bar = (_q < short.bars[0]) ? 0 : 1;
                if (_p.state == "out" && _p.how == "bar") seen = true;
                if (scene == "over")
                {
                    hint = !_in ? ((_d < 500) ? "HOLD RIGHT..." : "WAY AHEAD!") : ((_q < short.bars[0] + 30) ? "JUMP!" : ((_q < 210) ? "STAY ON THE ICE..." : "... AND JUMP AGAIN!"));
                    slow = _in && _p.z > 0;
                }
                else hint = !seen ? (_in ? ((_q > 190) ? "AND IF YOU HIT A BAR?" : "INTO THE CLOSED WAY...") : "HOLD RIGHT...") : (tap(_p, _c) ? "TAP JUMP TO GET UP!" : ((_p.state == "out") ? "BONK!" : "BACK TO THE BEGINNING!"));
                if (_p.state == "skate" && _in && _p.z <= 0 && _q > short.bars[_bar] - 55 && _q < short.bars[_bar] && (scene == "over" || _bar == 0)) _c.jump_pressed = true;
                if (scene == "over" && !_in && _d > 1100) over(20);
                if (scene == "hit" && seen && _p.state == "skate") over(50);
                break;

            case "punch":
            case "dodge":
                if (scene_t == 26)
                {
                    _g.who = teacher;
                    _g.state = "lift";
                    _g.t = 0;
                    fist_to(0, 0, 1);
                    _g.arm = (_g.x < GIANT_X) ? -1 : 1;
                    sound("growl");
                }
                if (_g.state == "back") seen = true;
                slow = _g.state == "drop";
                hint = !seen ? ((_g.state == "drop") ? ((scene == "punch") ? "RED: IT COMES DOWN THERE!" : "OUT OF THE RING!") : "HERE HE COMES...") : ((scene == "dodge") ? "MISSED YOU!" : ((_g.taps[teacher] >= GIANT_TAPS) ? "THAT'S ALL YOU CAN DO..." : (tap(_p, _c) ? "TAP JUMP " + string(GIANT_TAPS) + " TIMES!" : (stuck(_p) ? "BOOM!" : "... AND ON YOU GO!"))));
                if (scene == "dodge" && _g.state == "drop" && _g.t > 5) { if (beside(_g.x, _g.y).side > 0) _c.left = true; else _c.right = true; }
                else follow(_p, _c, 0);
                if (seen && _p.state == "skate") over((scene == "dodge") ? 60 : 40);
                break;
        }
    };

    // ---------- Drawing ----------

    static look_on = function(_much)
    {
        var _p = snakes[teacher], _to = at(_p.x + _p.vx * 10, _p.y + _p.vy * 6);
        zoom = lerp(zoom, zoom_to, _much);
        var _w = HOWTO_W / 2 / zoom, _h = HOWTO_H / 2 / zoom;
        cam_x = clamp(lerp(cam_x, _to[0], _much), _w, SKATE_W - _w);
        // (The snowman's page looks up a bit, to him.)
        cam_y = clamp(lerp(cam_y, _to[1] - ((page == SKATETO.GIANT) ? 50 : 14), _much), _h, SKATE_H - _h);
    };

    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _j = shake * 0.1;
        draw_clear(make_colour_rgb(28, 24, 76));
        matrix_set(matrix_world, matrix_multiply(matrix_build(HOWTO_W / 2 - cam_x * zoom + random_range(-_j, _j), HOWTO_H / 2 - cam_y * zoom + random_range(-_j, _j), 0, 0, 0, 0, zoom, zoom, 1), _m));
        draw_rink();
        matrix_set(matrix_world, _m);
        if (slow) hud_text(HOWTO_W / 2, HOWTO_H - 15, "SLOW MOTION", 0.28, fa_center, make_colour_rgb(190, 210, 255));
        if (scene_no == 0 || scene_t > 10) return;
        draw_set_colour(c_black);
        draw_set_alpha(1 - scene_t / 11);
        draw_rectangle(-1, -1, HOWTO_W + 1, HOWTO_H + 1, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    phase = "go";
    t = 1;
    set_up(0);
}
