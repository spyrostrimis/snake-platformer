/// LETTER HISS-TERIA, HOW TO PLAY: the pages before each level of the word contest (see scr_xmas_howto), for somebody
/// who has never played such a game. The contest in their window is the real one (HissWord), in the level that the page
/// is about, so it always shows the rules, speeds and sizes as they are in scr_xmas_word; only what comes, and when, is
/// put there by hand, and its two snakes are played by the scripts below. The snake of the player at this PC is the one
/// that shows how it's done.
///
/// The first two pages are about every level, and come before the first one that is played. A page has a few short
/// scenes, one after another: scenes_of lists them, set_up sets a scene up, teach and rival say what the two snakes
/// press in it, and over ends it. All places are given for a snake that starts on the left: for player 2, who starts on
/// the right, it's all the other way round (at_x), as the levels are the same on both sides.

/// The pages' places in the list below.
enum WORDTO { WORD, MOVES, MANGO, BEES, MAGIC, HOUSE, PEPPER, TREATS, GHOST, QUEEN }

/// The pages before level _at (_fresh: the first one played, so those about every level come too). _first: player 1's
/// snake; _me: the player whose snake shows it (online: this PC's).
function xmas_word_howto(_first, _me, _at, _fresh)
{
    static _run = { acts: ["left", "right"], label: ["RUN"] };
    static _jump = { acts: ["jump"], label: ["JUMP"] };
    static _tongue = { acts: ["tongue"], label: ["TONGUE"] };
    static _levels = xmas_word_levels();
    // (at: the level it's about, and shown before. always: it's about every level.)
    static _pages =
    [
        {
            title: "THE HIDDEN WORD", at: 0, always: true,
            text: ["You both look for the same hidden word, and each fills their own copy at their side.",
                   "The first to fill it wins! A wrong letter costs nothing."],
            keys: [_run, _jump],
        },
        {
            title: "JUMP, DROP AND TONGUE", at: 0, always: true,
            text: ["Jump up to a platform. Hold down and press jump to drop through it. Take letters with",
                   "your body, or from further away with your tongue. After " + string(_levels[0].life div 60) + " seconds they're gone!"],
            keys: [_jump, { acts: ["down"], label: ["DOWN + JUMP:", "DROP THROUGH"] }, _tongue],
        },
        {
            title: "MANGO'S SNOW-HONEY", at: 0, always: false,
            text: ["Mango shows you his snow-honey before he throws it: get out of its way!",
                   "It hit you, and you're stuck? Tap jump, again and again, to get free sooner."],
            keys: [_run, { acts: ["jump"], label: ["STUCK? TAP IT", "TO GET FREE"] }],
        },
        {
            title: "WINTER-BEES", at: 1, always: false,
            text: ["A bee's sting sends you back to where you started, but you keep your letters.",
                   "Knock the bees out with your tongue!"],
            keys: [{ acts: ["tongue"], label: ["TONGUE: KNOCK", "A BEE OUT"] }, _run],
        },
        {
            title: "THE MAGIC MUSHROOM", at: 1, always: false,
            text: ["Only your tongue can pick it. It makes you super fast for " + string(SHROOM_FAST div 60) + " seconds:",
                   "be at the letters before your rival!"],
            keys: [{ acts: ["tongue"], label: ["TONGUE: PICK", "THE MUSHROOM"] }, _run],
        },
        {
            title: "VOWELS ARE IN THE HOUSE", at: 2, always: false,
            text: ["A, E, I, O and U only come in the flower inside the house: go in by a side door!",
                   "The flower shakes, opens with a letter, and shuts again. Then it brings another one."],
            keys: [_run, _jump, { acts: ["tongue"], label: ["TONGUE: BEES", "AND LETTERS"] }],
        },
        {
            title: "THE PEPPER-MUSHROOM", at: 2, always: false,
            text: ["Pick this one with your tongue too: for " + string(PEPPER_LONG div 60) + " seconds your tongue is twice as long.",
                   "Now it reaches the flower from the door!"],
            keys: [_tongue, _run],
        },
        {
            title: "TRICK OR TREAT?", at: 3, always: false,
            text: ["The letters are in the pumpkins: open them with your tongue. In a treat is a letter, for",
                   "whoever takes it first. Does its face flicker green? That's a trick: leave it shut!"],
            keys: [{ acts: ["tongue"], label: ["TONGUE: OPEN", "A PUMPKIN"] }, _jump, _run],
        },
        {
            title: "THE GHOST", at: 3, always: false,
            text: ["In a trick is a ghost, and it chases you. Its touch swaps your left and right for " + string(GHOST_SWAP div 60),
                   "seconds! Get rid of it with your tongue before it gets you."],
            keys: [{ acts: ["tongue"], label: ["TONGUE: GET", "RID OF IT"] }, _run],
        },
        {
            title: "THE QUEEN BEE", at: 4, always: false,
            text: ["She flies through everything, and your tongue can't hurt her. When she rears back,",
                   "jump out of her way! Once she has stung a snake, she leaves."],
            keys: [_jump, _run],
        },
    ];
    var _list = [], _nos = [];
    for (var _i = 0; _i < array_length(_pages); _i++) if (_pages[_i].always ? _fresh : _pages[_i].at == _at) { array_push(_list, _pages[_i]); array_push(_nos, _i); }
    return new HissHowTo("LETTER HISS-TERIA", _list, method({ first: _first, me: _me, nos: _nos, pages: _pages }, function(_page) { return new HissWordDemo(first, me, nos[_page], pages[nos[_page]].at); }));
}

/// The word in the window of page _page (a WORDTO).
function xmas_word_demo_word(_page)
{
    static _all = ["SANTA", "HOLLY", "CAROL", "COOKIE", "SUGAR", "NUTMEG", "RAISIN", "POTION", "SPIDER", "WINTER"];
    return _all[_page];
}

/// The contest in the window of page _page (a WORDTO), in level _level.
function HissWordDemo(_first, _me, _page, _level) : HissWord(_first, _level, xmas_word_demo_word(_page)) constructor
{
    page = _page;
    teacher = _me;              // the snake that shows it; the other one is its rival
    mirrored = false;           // (left is left for both players)
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    lit = { left: 0, right: 0, down: 0, jump: 0, tongue: 0, parry: 0 };
    ticks = 0;                  // steps, counting those left out in slow motion
    at = 0;                     // the scene
    scene = "";                 // ... its name
    scene_t = 0;                // ... and steps since it began
    part = 0;                   // how far it is
    part_t = 0;                 // ... and steps since then
    close_t = -1;               // steps until it's over, once all was shown
    slow = false;               // slow motion
    give = "";                  // the letter that comes in the next flower or pumpkin
    whole = _page == WORDTO.WORD;       // the window shows the whole screen, with the words down the walls
    cam_x = 0;                  // what it shows of the level: its left and top edges...
    cam_y = 0;
    cam_s = HOWTO_W / view_w;   // ... and how big it is
    row = !(_page == WORDTO.MANGO || _page == WORDTO.GHOST || _page == WORDTO.QUEEN);       // the word is shown at the bottom

    label = function(_pid) { return (_pid == teacher) ? "YOU" : "RIVAL"; };
    sound = function(_name) { if (!quiet) obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!quiet) xmas_sfx(_name); };
    award = function(_who) {};
    tap_text = function(_p) { return "TAP JUMP!"; };
    text_size = function(_size) { return _size * 0.92 / cam_s; };
    next_letter = function() { return give; };
    next_vowel = function() { return give; };

    controls = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false };
        if (winner >= 0) return _c;
        if (_p.pid != teacher) { rival(_p, _c); return _c; }
        teach(_p, _c);
        if (_c.left) lit.left = 4;
        if (_c.right) lit.right = 4;
        if (_c.down) lit.down = 4;
        if (_c.jump_pressed) lit.jump = 12;
        if (_c.tongue) lit.tongue = 16;
        return _c;
    };

    // (Mango is only on his own page.)
    if (page != WORDTO.MANGO)
    {
        step_mango = function() {};
        draw_mango = function() {};
    }

    word_step = step;
    step = function()
    {
        // (In slow motion every other step is left out.)
        ticks++;
        if (slow && ticks mod 2 == 0) return;
        var _names = ["left", "right", "down", "jump", "tongue"];
        for (var _i = 0; _i < 5; _i++) if (lit[$ _names[_i]] > 0) lit[$ _names[_i]]--;
        scene_t++;
        part_t++;
        // (Nothing comes by itself.)
        next_t = 9999;
        bee_t = 9999;
        shroom_t = 9999;
        worm.wait = 9999;
        for (var _i = 0; _i < array_length(bees); _i++) fly_bee(bees[_i]);
        word_step();
        if (winner >= 0) { hint = "YOUR WORD IS FULL: YOU WIN!"; over(125); }
        if (close_t > 0) close_t--;
        // (The last number is only in case something didn't happen.)
        if (close_t != 0 && scene_t < 900) return;
        if (at + 1 < array_length(scenes_of())) set_up(at + 1); else done = true;
    };

    // ---------- The scenes ----------

    /// The scenes of this page.
    static scenes_of = function()
    {
        static _all = [["fill"], ["jump", "drop", "tongue", "vanish"], ["dodge", "stuck"], ["stung", "zap"], ["magic"], ["flower", "fetch"],
                       ["short", "pepper", "long"], ["treat", "trick"], ["boo", "yum"], ["hunt", "rear", "tough"]];
        return _all[page];
    };

    /// Sets scene _at up.
    static set_up = function(_at)
    {
        at = _at;
        scene = scenes_of()[_at];
        scene_t = 0;
        part = 0;
        part_t = 0;
        close_t = -1;
        slow = false;
        hint = "";
        give = "";
        letters = [];
        flying = [];
        honeys = [];
        bees = [];
        treats = [];
        ghosts = [];
        bits = [];
        shroom = undefined;
        queen.state = "away";
        queen.t = 0;
        queen.visits = 0;
        for (var _i = 0; _i < array_length(flowers); _i++) { flowers[_i].state = "shut"; flowers[_i].t = -9999; flowers[_i].letter = undefined; }
        var _me = snakes[teacher], _it = snakes[1 - teacher];
        has(_me, "");
        has(_it, "");
        // (Where the rival isn't wanted, it's at its start, out of the picture.)
        place(_me, 124, floor_y);
        place(_it, view_w - 124, floor_y, -1);
        switch (scene)
        {
            case "fill":
                has(_me, "SA");
                has(_it, "SN");
                letter("N", 240, floor_y - 21);
                letter("T", 560, floor_y - 21);
                break;

            case "jump":
                look(90, 180);
                letter("H", 236, 317);
                break;
            case "drop":
                look(90, 180);
                has(_me, "H");
                place(_me, 236, 338);
                letter("O", 236, floor_y - 21);
                break;
            case "tongue":
                look(90, 180);
                has(_me, "HO");
                place(_me, 150, floor_y);
                letter("L", 312, floor_y - 21);
                break;
            case "vanish":
                look(90, 180);
                has(_me, "HOL");
                place(_me, 480, floor_y, -1);
                letter("Y", 200, 317, level.life - WORD_FADE - 40);
                break;

            case "dodge":
            case "stuck":
                look(64, 180);
                place(_me, 380, floor_y, -1);
                // He hangs on the vine, and stays there.
                mango.s = 90;
                if (teacher == 1) mango.s = mango_way() - mango.s;
                mango.to = mango.s;
                mango.rest = 9999;
                mango.throw_t = 45;
                mango.aim_t = 0;
                mango.show_t = 0;
                mango.target = 1 - teacher;     // (they take turns: now it's the teacher's)
                place_mango();
                break;

            case "stung":
                look(64, 180);
                has(_me, "COK");
                place(_me, 330, floor_y);
                bee(530, 398, 60, 398);
                break;
            case "zap":
                look(64, 180);
                has(_me, "COK");
                place(_me, 200, floor_y);
                bee(500, 398, 60, 398);
                letter("E", 420, floor_y - 21);
                break;
            case "magic":
                look(64, 72, 672);
                has(_me, "SUG");
                has(_it, "SUG");
                place(_me, 130, floor_y);
                place(_it, 84, floor_y);
                shroom = { x: at_x(262), y: floor_y, hx: at_x(262), hy: floor_y, kind: "magic", age: 20, by_pid: -1, pull: 0 };
                letter("R", 690, floor_y - 21);
                break;

            case "flower":
                look(260, 176);
                has(_me, "NTM");
                place(_me, 360, house.floor);
                give = "U";
                flowers[0].t = VOWEL_REST - 30;
                break;
            case "fetch":
                look(110, 206);
                has(_me, "NTMG");
                place(_me, 150, 440);
                open_flower("U");
                bee(486, 384, 452, 384);
                bees[0].guard = true;
                break;
            case "short":
            case "long":
                look(150, 176);
                has(_me, "RSN");
                place(_me, 308, 342);
                open_flower("A");
                if (scene == "long") { _me.long_t = PEPPER_LONG - 60; }
                break;
            case "pepper":
                look(80, floor_y + 32 - 270);
                has(_me, "RSN");
                place(_me, 150, floor_y);
                shroom = { x: at_x(300), y: floor_y, hx: at_x(300), hy: floor_y, kind: "pepper", age: 20, by_pid: -1, pull: 0 };
                break;

            case "treat":
                look(130, 405);
                has(_me, "POT");
                place(_me, 316, floor_y);
                give = "I";
                pumpkin(414, false);
                break;
            case "trick":
                look(130, 405);
                has(_me, "POT");
                place(_me, 316, floor_y);
                pumpkin(414, true);
                treats[0].t = 40;
                break;
            case "boo":
                look(130, 405);
                place(_me, 376, floor_y);
                ghost(505, 535);
                break;
            case "yum":
                look(130, 405);
                place(_me, 326, floor_y);
                ghost(510, 622);
                break;

            case "hunt":
                look(96, 405);
                place(_me, 500, floor_y, -1);
                hunter(540, 470);
                queen.rest = 9999;
                break;
            case "rear":
                look(96, 405);
                place(_me, 230, floor_y);
                hunter(560, 610);
                queen.rest = 0;
                break;
            case "tough":
                look(96, 405);
                place(_me, 260, floor_y);
                hunter(520, 610);
                queen.rest = 9999;
                break;
        }
    };

    static at_x = function(_x) { return (teacher == 0) ? _x : view_w - _x; };

    /// The window shows the level from _x, _y, so wide (its shape is always the window's).
    static look = function(_x, _y, _wide = 480)
    {
        cam_s = HOWTO_W / _wide;
        cam_x = (teacher == 0) ? _x : view_w - _x - _wide;
        cam_y = _y;
    };

    /// Snake _p stands at _x on the ground at _y, facing to the other side (_way 1) or to its own, with nothing going on.
    static place = function(_p, _x, _y, _way = 1)
    {
        static _none = ["vx", "vy", "coyote", "buffer", "tongue_t", "tongue_len", "honey_t", "honey_cd", "out_t", "safe_t", "fast_t", "long_t", "swap_t", "swap_cd", "note_t"];
        for (var _i = 0; _i < array_length(_none); _i++) _p[$ _none[_i]] = 0;
        _p.x = at_x(_x);
        _p.y = _y - 12;
        _p.facing = (teacher == 0) ? _way : -_way;
        _p.ground = true;
        _p.dipped = false;
        _p.tongue_max = WORD_TONGUE;
        _p.len = 5;
        for (var _k = 0; _k < BODY_MAX; _k++) _p.segs[_k] = [_p.x - _p.facing * (_k + 1) * 11, _p.y + 4];
    };

    /// Snake _p has the letters _got of the word already.
    static has = function(_p, _got)
    {
        _p.got = _got;
        for (var _i = 0; _i < string_length(word); _i++) _p.shown[_i] = letter_is_guessed(_got, string_char_at(word, _i + 1)) ? 30 : 0;
    };

    static letter = function(_ch, _x, _y, _age = 0)
    {
        array_push(letters, { ch: _ch, x: at_x(_x), y: _y, hx: at_x(_x), by: _y, bob: 0, age: _age, by_pid: -1, pull: 0 });
    };

    /// A bee at _x, _y, on its way to _to_x, _to_y.
    static bee = function(_x, _y, _to_x, _to_y)
    {
        array_push(bees, { x: at_x(_x), y: _y, vx: 0, vy: 0, way: [], at: 0, t: 9999, stay: 0, leaving: false, face: (_to_x > _x) == (teacher == 0) ? 1 : -1, guard: false, grow: 1, to: [at_x(_to_x), _to_y], from: [at_x(_x), _y] });
    };

    /// It stays on its way: there, and back again.
    static fly_bee = function(_b)
    {
        if (point_distance(_b.x, _b.y, _b.to[0], _b.to[1]) < 22) { var _q = _b.to; _b.to = _b.from; _b.from = _q; }
        _b.way = [_b.to];
        _b.at = 0;
        _b.t = 9999;
    };

    static pumpkin = function(_x, _trick) { array_push(treats, { x: at_x(_x), y: floor_y, trick: _trick, t: 0, open: false }); };

    /// A ghost that is out already, after the teacher.
    static ghost = function(_x, _y) { array_push(ghosts, { x: at_x(_x), y: _y, vx: 0, vy: 0, way: [], at: 0, t: 46, face: 1, target: teacher }); };

    /// The Queen Bee is there, and hunts the teacher.
    static hunter = function(_x, _y)
    {
        var _q = queen;
        _q.state = "hunt";
        _q.x = at_x(_x);
        _q.y = _y;
        _q.vx = 0;
        _q.vy = 0;
        _q.stay = 1200;
        _q.target = teacher;
        // (She doesn't want the other one.)
        snakes[1 - teacher].safe_t = 9999;
    };

    /// The flower is open, with _ch in it.
    static open_flower = function(_ch)
    {
        var _f = flowers[0];
        letter(_ch, view_w / 2, _f.foot - 20);
        _f.letter = letters[0];
        _f.state = "open";
        _f.t = 20;
    };

    /// All was shown: the scene ends in _n steps.
    static over = function(_n) { if (close_t < 0) close_t = _n; };

    /// The scene goes on to its next part.
    static next = function() { part++; part_t = 0; };

    // ---------- What the two do ----------

    /// The snake that shows how it's done: what it presses now goes in _c.
    static teach = function(_p, _c)
    {
        var _x = at_x(_p.x), _bee = (array_length(bees) > 0) ? bees[0] : undefined;
        switch (scene)
        {
            case "fill":
                if (part == 0)
                {
                    hint = (part_t < 100) ? "YOU BOTH LOOK FOR THE SAME WORD" : "TAKE THE LETTERS IN IT!";
                    if (part_t > 100) run(_p, _c, 240);
                    if (letter_is_guessed(_p.got, "N")) next();
                }
                else if (part == 1)
                {
                    hint = "IT GOES INTO YOUR WORD";
                    if (part_t > 80) next();
                }
                else if (part == 2)
                {
                    hint = "YOUR RIVAL FILLS THEIR OWN";
                    if (letter_is_guessed(snakes[1 - teacher].got, "T") && part_t > 110) { next(); letter("K", 340, floor_y - 21); }
                }
                else if (part == 3)
                {
                    hint = (_p.note_t > 0) ? "NOT IN THE WORD: IT COSTS NOTHING" : "WHAT ABOUT THIS ONE?";
                    if (part_t > 40) run(_p, _c, 340);
                    if (array_length(letters) == 0 && _p.note_t == 0) { next(); letter("T", 200, 317); }
                }
                else
                {
                    hint = "THE LAST ONE!";
                    if (part_t > 40) { run(_p, _c, 200); hop(_p, _c, _x < 332); }
                }
                break;

            case "jump":
                hint = (_p.y > 340 || !_p.ground) ? "JUMP UP..." : "... TO A PLATFORM";
                if (scene_t < 40) break;
                run(_p, _c, 236);
                hop(_p, _c, _x > 128 && _p.y > 340);
                if (letter_is_guessed(_p.got, "H")) over(45);
                break;

            case "drop":
                hint = (_p.y < 340 && _p.ground) ? "HOLD DOWN, AND PRESS JUMP..." : "... TO DROP THROUGH!";
                _c.down = scene_t > 40 && _p.y < 340;
                _c.jump_pressed = scene_t == 85;
                if (scene_t > 86 && _p.ground) over(45);
                break;

            case "tongue":
                hint = letter_is_guessed(_p.got, "L") ? "GOT IT!" : "YOUR TONGUE REACHES FAR!";
                if (scene_t < 40) break;
                if (_x < 196) run(_p, _c, 200);
                else if (abs(_p.vx) < 0.1) lick(_p, _c);
                if (letter_is_guessed(_p.got, "L")) over(50);
                break;

            case "vanish":
                hint = (array_length(letters) == 0) ? "TOO LATE: IT'S GONE!" : ((letters[0].age > level.life - WORD_FADE) ? "IT BLINKS: BE QUICK!" : "LETTERS DON'T STAY...");
                if (scene_t > 105 && array_length(letters) > 0) run(_p, _c, 300);
                if (array_length(letters) == 0) over(60);
                break;

            case "dodge":
                if (array_length(honeys) > 0 && part == 0) next();
                if (array_length(honeys) == 0 && part == 1) next();
                hint = (part == 2) ? "IT MISSED YOU!" : ((part == 1) ? "OUT OF THE WAY!" : ((mango.aim_t > 0) ? "HE SHOWS IT FIRST!" : "HERE IS MANGO..."));
                slow = mango.aim_t > 0 || part == 1;
                if (part == 1) run(_p, _c, 500);
                if (part == 2) over(50);
                break;

            case "stuck":
                if (part == 0 && _p.honey_t > 0) next();
                if (part == 1 && _p.honey_t == 0) next();
                hint = (part == 2) ? "FREE!" : ((part == 1) ? ((part_t < 35) ? "STUCK!" : "TAP JUMP, AGAIN AND AGAIN!") : "TOO SLOW...");
                _c.jump_pressed = part == 1 && part_t > 35 && part_t mod 9 == 0;
                if (part == 2) { run(_p, _c, 460); over(60); }
                break;

            case "stung":
                if (part == 0 && _p.out_t > 0) next();
                if (part == 1 && _p.out_t == 0) next();
                hint = (part == 0) ? "A BEE! DON'T TOUCH IT..." : ((part == 1) ? "OUCH! BACK TO YOUR START" : "BUT YOU KEEP YOUR LETTERS");
                if (part == 0 && scene_t > 40 && _x < 390) run(_p, _c, 400);
                if (part == 2) over(80);
                break;

            case "zap":
                if (part == 0 && array_length(bees) == 0) next();
                hint = (part == 0) ? "USE YOUR TONGUE..." : "IT'S OUT!";
                slow = part == 0 && abs(_bee.x - _p.x) < 190;
                if (part == 0 && abs(_bee.x - _p.x) < 112) lick(_p, _c);
                if (part == 1 && part_t > 25) run(_p, _c, 420);
                if (letter_is_guessed(_p.got, "E")) over(45);
                break;

            case "magic":
                if (part == 0 && _p.fast_t > 0) next();
                hint = letter_is_guessed(_p.got, "R") ? "FIRST!" : ((part == 0) ? ((scene_t < 50) ? "THE MAGIC MUSHROOM!" : "PICK IT WITH YOUR TONGUE") : "SUPER SPEED!");
                if (part == 1) run(_p, _c, 690);
                else if (scene_t > 50) { if (_x < 180) run(_p, _c, 184); else lick(_p, _c); }
                break;

            case "flower":
                var _f = flowers[0];
                if (_f.state == "open" && part mod 2 == 0) next();
                if (_f.state == "shutting" && part mod 2 == 1) { next(); give = "E"; }
                hint = (part == 0) ? "IT SHAKES: A LETTER IS COMING" : ((part == 1) ? "IT'S OPEN: A VOWEL!" : ((part == 2) ? "IT SHUTS AGAIN..." : "... AND BRINGS ANOTHER ONE!"));
                // (It doesn't stay as long as it would.)
                if (part == 1 && part_t == 70) _f.letter.age = level.life - 100;
                if (part == 2 && _f.state == "shut" && _f.t < VOWEL_REST - 5) _f.t = VOWEL_REST - 5;
                if (part == 3) over(75);
                break;

            case "fetch":
                if (part == 0 && _x > 300) next();
                if (part == 1 && array_length(bees) == 0) next();
                hint = letter_is_guessed(_p.got, "U") ? "GOT THE VOWEL!" : ((part == 0) ? "IN BY A SIDE DOOR..." : ((part == 1) ? "A BEE ON GUARD: TONGUE!" : "JUMP!"));
                if (part == 0 && scene_t > 45) { run(_p, _c, 370); hop(_p, _c, _x > 186); }
                if (part == 1) { if (_x < 372) run(_p, _c, 385); if (_p.ground && _p.y > 380 && abs(_p.vx) < 0.1 && part_t > 45) lick(_p, _c); }
                if (part == 2 && part_t > 15) { run(_p, _c, 500); hop(_p, _c, _x > 415 && !letter_is_guessed(_p.got, "U")); }
                if (letter_is_guessed(_p.got, "U")) over(60);
                break;

            case "short":
                hint = (scene_t < 60) ? "FROM THE DOOR..." : "... YOUR TONGUE IS TOO SHORT";
                if (scene_t == 60 || scene_t == 100) lick(_p, _c);
                if (scene_t > 135) over(1);
                break;

            case "pepper":
                hint = (_p.long_t > 0) ? "A GIANT TONGUE!" : "THE HOT PEPPER-MUSHROOM";
                if (_p.long_t == 0) { if (scene_t > 35) { if (_x < 205) run(_p, _c, 210); else lick(_p, _c); } }
                else if (_p.long_t < PEPPER_LONG - 30 && _p.long_t > PEPPER_LONG - 45) lick(_p, _c);
                if (_p.long_t > 0) over(75);
                break;

            case "long":
                hint = letter_is_guessed(_p.got, "A") ? "GOT IT!" : "NOW IT REACHES!";
                if (scene_t == 50) lick(_p, _c);
                if (letter_is_guessed(_p.got, "A")) over(70);
                break;

            case "treat":
                if (part == 0 && treats[0].open) next();
                hint = letter_is_guessed(_p.got, "I") ? "GOT IT!" : ((part == 0) ? "OPEN IT WITH YOUR TONGUE" : "A TREAT: TAKE THE LETTER!");
                if (part == 0 && scene_t > 50) { if (_x < 336) run(_p, _c, 340); else lick(_p, _c); }
                if (part == 1 && part_t > 40) { run(_p, _c, 414); hop(_p, _c, _x > 384 && !letter_is_guessed(_p.got, "I")); }
                if (letter_is_guessed(_p.got, "I")) over(55);
                break;

            case "trick":
                if (part == 0 && treats[0].open) next();
                hint = (part == 0) ? ((scene_t < 170) ? "ITS FACE FLICKERS GREEN..." : "OPEN IT ANYWAY?") : "A TRICK: A GHOST!";
                if (part == 0 && scene_t > 185) { if (_x < 336) run(_p, _c, 340); else lick(_p, _c); }
                if (part == 1) { if (part_t > 25) run(_p, _c, 310); over(75); }
                break;

            case "boo":
                // (It wants to go one way, and goes the other.)
                if (part == 0 && _p.swap_t > 0) next();
                if (part == 1 && part_t > 105) next();
                hint = (part == 0) ? "A GHOST AFTER YOU..." : ((part == 1) ? ((part_t < 45) ? "BOO!" : "YOU PRESS ONE WAY...") : "... AND GO THE OTHER!");
                if (part == 1 && part_t > 45 && _x > 322) press(_c, 1);
                if (part == 2 && part_t < 70 && _x < 408) press(_c, -1);
                if (part == 2) over(100);
                break;

            case "yum":
                if (part == 0 && array_length(ghosts) == 0) next();
                hint = (part == 0) ? "USE YOUR TONGUE..." : "THE GHOST IS GONE!";
                if (part == 0)
                {
                    var _g = ghosts[0];
                    slow = abs(_g.x - _p.x) < 150;
                    if (abs(_g.x - _p.x) < 104 && abs(_g.y - _p.y - 6) < 20) lick(_p, _c);
                }
                else { slow = false; over(60); }
                break;

            case "hunt":
                hint = "SHE FLIES THROUGH EVERYTHING!";
                if (scene_t > 15) run(_p, _c, 130);
                if (scene_t > 120) over(1);
                break;

            case "rear":
                if (part == 0 && queen.state == "aim") next();
                if (part == 1 && queen.state == "dash") next();
                if (part == 2 && queen.state == "hunt") { next(); queen.rest = 9999; }
                hint = ["HERE SHE COMES...", "SHE REARS BACK...", "... JUMP!", "SHE MISSED YOU!"][part];
                slow = part == 1 || part == 2;
                hop(_p, _c, part == 2 && part_t < 4);
                if (part == 3) over(24);
                break;

            case "tough":
                if (part == 0 && _p.out_t > 0) next();
                hint = (part == 1) ? ((part_t < 60) ? "OUCH!" : "AFTER ONE STING SHE LEAVES") : ((_p.note_t > 0) ? "YOUR TONGUE CAN'T HURT HER!" : "USE YOUR TONGUE?");
                slow = part == 0 && _p.note_t > 0;
                if (part == 0 && abs(queen.x - _p.x) < 128) lick(_p, _c);
                if (part == 1) over(140);
                break;
        }
    };

    /// The other one: it only does something where it's in the picture.
    static rival = function(_p, _c)
    {
        var _it = snakes[teacher];
        if (scene == "fill" && part == 2 && part_t > 20) run(_p, _c, 560);
        // (A race for the letter, from the moment the other one has its mushroom.)
        if (scene == "magic" && part == 1) run(_p, _c, 640);
        if (scene == "magic" && letter_is_guessed(_it.got, "R")) over(80);
    };

    /// Presses the key to the other side (_way 1), or to the snake's own.
    static press = function(_c, _way) { if (_way == ((teacher == 0) ? 1 : -1)) _c.right = true; else _c.left = true; };

    /// Snake _p runs to _x, and stops there.
    static run = function(_p, _c, _x)
    {
        var _to = at_x(_x) - _p.x;
        if (abs(_to) < 4 || (_p.vx * _to > 0 && sqr(_p.vx) / 0.8 >= abs(_to))) return;
        if (_to > 0) _c.right = true; else _c.left = true;
    };

    /// Snake _p jumps, once _when, as high as it can.
    static hop = function(_p, _c, _when)
    {
        _c.jump_pressed = _when && _p.ground;
        _c.jump_held = _c.jump_pressed || _p.vy < 0;
    };

    static lick = function(_p, _c) { _c.tongue = _p.tongue_t == 0; };

    // ---------- Drawing ----------

    /// Fills the window.
    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _x = -cam_x * cam_s, _y = -cam_y * cam_s, _s = cam_s * zoom;
        draw_field(matrix_multiply(matrix_build(_x, _y, 0, 0, 0, 0, _s, _s, 1), _m), matrix_multiply(matrix_build(_x, _y, 0, 0, 0, 0, cam_s, cam_s, 1), _m));
        matrix_set(matrix_world, _m);
        // (A dark band, so what is said can be read over anything.)
        if (hint != "")
        {
            draw_set_colour(make_colour_rgb(10, 8, 30));
            draw_set_alpha(0.5);
            draw_rectangle(-1, 9, HOWTO_W + 1, 31, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        if (winner >= 0 && end_t > 40) xmas_rainbow_text(HOWTO_W / 2, 58, word + "!", 0.9);
        if (slow) hud_text(HOWTO_W / 2, HOWTO_H - 15, "SLOW MOTION", 0.28, fa_center, make_colour_rgb(190, 210, 255));
        // (Each scene comes out of the dark. The first one does it by itself.)
        if (at == 0 || scene_t > 10) return;
        draw_set_colour(c_black);
        draw_set_alpha(1 - scene_t / 11);
        draw_rectangle(-1, -1, HOWTO_W + 1, HOWTO_H + 1, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    // Seen from near there are no walls: the teacher's word is at the bottom of the window, on its side of it.
    if (!whole)
    {
        slot_x = function(_pid, _slot = 0)
        {
            var _x = (teacher == 0) ? 16 + _slot * 21 : HOWTO_W - 16 - (string_length(word) - 1 - _slot) * 21;
            return (cam_x + ((_pid == teacher) ? _x : -200) / cam_s) / zoom;
        };
        slot_y = function(_slot) { return (cam_y + (HOWTO_H - 14) / cam_s) / zoom; };
        draw_wall = function(_pid) {};
        draw_strip = function()
        {
            if (!row) return;
            var _p = snakes[teacher], _s = 0.62 / (cam_s * zoom);
            for (var _i = 0; _i < string_length(word); _i++)
            {
                var _in = _p.shown[_i], _x = slot_x(teacher, _i), _y = slot_y(_i);
                if (_in == 0) draw_sprite_ext(spr_orb, 0, _x, _y, _s, _s, 0, make_colour_rgb(90, 100, 140), 1);
                else draw_bubble(_x, _y, string_char_at(word, _i + 1), _s * (1 + max(0, 1 - _in / 14) * 0.5), slot_colour(_i));
            }
        };
    }

    phase = "go";
    t = 1;
    set_up(0);
}
