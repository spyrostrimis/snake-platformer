/// LETTER HISS-TERIA: the word contest of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on
/// one PC, or online (see scr_xmas_word_net), on one screen, like Bubble Bobble: platforms to jump on, and letters that come and go.
///
/// Both snakes look for the same hidden word. Each has its own copy of it at its side of the screen,
/// and fills it with the letters it takes, with its body or its tongue; the first with the whole word
/// wins. A letter is gone for both once one snake has it, so taking one the other needs holds it up.
/// A wrong letter, or one it has already, costs nothing.
///
/// Mango the monkey (obj_monkey, from the volcano) climbs the vines on both sides and swings along the
/// beam under the roof, and throws snow-honey: a snake it hits is stuck for a while, as in the levels
/// (pressing Jump wriggles it free sooner). It flies through the platforms,
/// as it does through logs there. He can't be touched himself.
///
/// Level 2 is a beehive. Winter-bees (obj_bee in a hat) come in by the gaps in the roof, wander about and
/// leave again; a snake they touch goes back to where it started, and the tongue knocks them out. Only the
/// tongue picks the magic mushroom, which makes a snake fast.
///
/// Level 3 is a gingerbread house in the middle, a closed shape with a door on each side. The only
/// vowels of the level come in the flower inside it, which is shown before the start (draw_notice). Its bees come
/// out of a hive under its ceiling: one is always inside, and only the others fly about outside (pick_guard). The
/// pepper-mushroom makes a snake's tongue twice as long, so it reaches the flower from a door.
///
/// Level 4 is Halloween at Christmas, in chocolate: a crooked tree under the moon. The letters are in pumpkins that
/// a tongue opens (treats). Some hold a trick: a ghost, and a snake it touches has its left and right swapped for a
/// while. A chocolate river runs through the ground: who falls in goes back to the start, and so does who gets in
/// the way of the worm that shoots up out of it (it bubbles there first).
///
/// The last level is a garden with a big tulip, half as big again, with more bees. The letters are in
/// flowers, which shake and glow, open, and shut again. The Queen Bee visits twice: she hunts the snakes,
/// nothing stops her, not even the platforms, and once she has stung one she leaves. The magic mushroom and the
/// pepper one take turns there.
///
/// No other enemy goes through a platform, a block or the roof, in any level: the bees and the ghosts find a way
/// around them (find_way), and Mango's vines and beam and the worm have nothing in their way. So leave room for them
/// in a level: 12 more than their size (BEE_ and GHOST_ SIDE, UP, DOWN), or there are places they can't get to. Only
/// the Queen Bee and the snow-honey fly through.
///
/// After the last level the snake that won the most levels is the Wordsolver Champion (draw_champion), and then
/// it's back to the cards.
///
/// The whole game is one struct, obj_game.xmas.contest (HissWord), played while obj_game's state is
/// "xword". Like the race, nothing of it is in a room. The snakes move as in the levels (the numbers
/// are those of obj_player), but both alike: they run, jump, drop through platforms (Down + Jump) and
/// use their tongues. A level is an entry in xmas_word_levels.
///
/// The walls with the words and the strip with the names are the same on the screen in every level, in
/// units of 800 x 450. The level between them has a zoom: at 1.5 it's 1200 x 675, and all in it smaller.
#macro WORD_W 800               // the screen, for the walls and the strip (640 x 360 of the HUD's units)
#macro WORD_H 450
#macro WORD_LEFT 64             // the walls' inner sides
#macro WORD_RIGHT 736
#macro WORD_TOP 36              // under the strip with the names
#macro WORD_BRICK 20            // how thick a platform is
#macro WORD_EVERY 40            // steps from one letter going to a new one coming
#macro WORD_THIRD 140           // steps more until a third one comes, when there are two
#macro WORD_POP 24              // steps a letter takes to appear: it can't be taken yet
#macro WORD_FADE 130            // how many of its last steps it blinks
#macro WORD_TONGUE 104          // how far a tongue reaches
#macro WORD_FORK 7              // ... and how much further its forked tip does
#macro WORD_FLY 30              // steps a letter flies to its place in the word
#macro MANGO_LOW 350            // the monkey's way: up the left vine from here...
#macro MANGO_HIGH 72            // ... to here, along the beam, and down the right one
#macro MANGO_IN 34              // how far from the walls he hangs on the vines
#macro MANGO_SPEED 2.4
#macro MANGO_AIM 30             // steps he shows his snow-honey before he throws it
#macro MANGO_WAIT 140           // steps from one throw to the next (and up to half as many more)
#macro HONEY_STUCK 120          // steps a snake is stuck in it...
#macro HONEY_WRIGGLE 14         // ... that many fewer for each press of Jump...
#macro HONEY_SAFE 120           // ... and steps after it until it can be stuck again
#macro FLOWER_STIR 100          // steps a flower shakes and glows before it opens
#macro FLOWER_EMPTY 45          // steps it stays open once its letter is taken
#macro FLOWER_SHUT 24           // steps it takes to shut
#macro FLOWER_REST 180          // steps until the same one can open again
#macro BEE_EVERY 150            // steps from one bee coming in to the next (and up to as many more)
#macro BEE_AFTER 300            // ... at least this many when one was knocked out
#macro BEE_STAY 900             // steps a bee stays (and up to as many more)
#macro BEE_SPEED 1.9
#macro BEE_SIDE 20              // its size, from its middle: to each side, up and down
#macro BEE_UP 22
#macro BEE_DOWN 15
#macro FLY_CELL 12              // the ways of bees are looked for in steps of this
#macro QUEEN_VISITS 2           // how often the Queen Bee comes: when a snake has a third of the word, and
                                // when one has two thirds, however long that takes; but at the latest...
#macro QUEEN_FIRST 1800         // ... after this many steps,
#macro QUEEN_NEXT 2400          // ... and this many after she left,
#macro QUEEN_APART 600          // ... and never sooner than this
#macro QUEEN_WARN 80            // steps the gap she comes by glows first
#macro QUEEN_STAY 1500          // steps until she gives up
#macro QUEEN_SPEED 2.7          // (a snake runs at 3.3)
#macro QUEEN_REACH 170          // how near she has to be for her quick sting...
#macro QUEEN_AIM 22             // ... steps she rears back for it...
#macro QUEEN_DASH 20            // ... steps it takes...
#macro QUEEN_DASH_SPEED 10
#macro QUEEN_REST 55            // ... and steps until she can do it again
#macro STING_FLY 36             // steps a stung snake flies back to where it started
#macro STING_SAFE 90            // ... and steps after it in which no bee can sting it
#macro SHROOM_FIRST 420         // steps until the first magic mushroom
#macro SHROOM_EVERY 700         // ... and from one going to the next
#macro SHROOM_BOTH 420          // ... the same in a level with both kinds, which take turns
#macro SHROOM_LIFE 720          // steps it stays
#macro SHROOM_FAST 420          // steps it makes a snake fast
#macro PEPPER_LONG 720          // steps the pepper-mushroom makes a snake's tongue long...
#macro PEPPER_REACH 208         // ... how far it reaches then...
#macro PEPPER_THICK 1.8         // ... and how much thicker it is
#macro VOWEL_REST 80            // steps until the flower of the vowels stirs again
#macro VOWEL_IDLE 0.25          // how often its vowel helps nobody (never twice running)
#macro WORD_NOTICE 300          // steps a notice is shown before the start
#macro CROWN_ROLL 110          // steps the drums roll before the champion is shown
#macro TREAT_LIFE 960           // steps a pumpkin stays
#macro TREAT_TRICK 0.35         // how often there's a ghost in it (never the first, nor twice running)
#macro TRICK_EVERY 100          // steps from one time a trick's face flickers green to the next
#macro GHOST_STAY 480           // steps a ghost stays
#macro GHOST_SPEED 2.3
#macro GHOST_SIDE 16            // its size, as a bee's
#macro GHOST_UP 18
#macro GHOST_DOWN 16
#macro GHOST_SWAP 240           // steps a snake it touched has left and right swapped...
#macro GHOST_SAFE 90            // ... and steps after that until it can be again
#macro WORM_EVERY 170           // steps from the worm going down to the next time it bubbles (and up to as many more)
#macro WORM_WARN 60             // steps it bubbles before it comes up...
#macro WORM_STAY 50             // ... it stays up...
#macro WORM_HIGH 168            // ... and how high it comes
#macro WORM_OFF 109             // how far from the middle, on either side
#macro HIVE_FIRST 260           // steps until the first bee comes out of the hive

/// The levels. zoom: how much bigger than the screen's 800 x 450 it is. ledges: the platforms, each
/// [first tile, tile after the last, y of its top] (tiles of 32; the walls are 2 tiles x zoom wide). A
/// jump rises 138, so rows 80 to 100 apart are one jump each.
/// half: more platforms, each [from, to, y, 1: of petals, 2: a branch]: from and to are counted in pixels from
/// the middle, and it's there on both sides of it (from 0: one, across the middle).
/// solids: blocks that stop a snake from the side and its tongue, counted the same way: [from, to, y of the top,
/// y of the bottom, look: 0 a stem, 1 a petal, 2 gingerbread, 3 chocolate]. A platform has to lie on the top of each.
/// gaps: then the roof is closed, but for these: each [x1, x2].
/// words: one is picked at random; wrong: how many different wrong letters are about; most: letters on
/// the screen at once; life: steps each stays. mango: with the monkey, his vines and his beam.
/// flowers (then the letters are only in them), on both sides too: [from the middle, y of the ground, 1 if it's tall].
/// river: half the width of the chocolate river in the middle of the ground (0: none), with its worm.
/// treats: the letters are in pumpkins. notice: what is shown before the start: "vowel", "trick" or "".
/// vowels: the flowers give only vowels, and there are none anywhere else.
/// bees: how many at the same time, at most; queen: whether the Queen Bee comes; shroom: "magic", "pepper", "both" (in turn) or "".
/// house: { half, top, floor, hive }: the room of the house in the middle (half its width, y of its ceiling by the
/// walls and of its floor), and the y its beehive hangs from. The bees come from there then, and not by gaps.
function xmas_word_levels()
{
    static _all =
    [
        {
            name: "MANGO'S VINES", hint: "Take the letters of the hidden word: the first to fill it wins!",
            find: "FIND THE CHRISTMAS WORD", zoom: 1, back: "night", brick: spr_xmas_brick, wall: spr_xmas_wall,
            shade: [make_colour_rgb(92, 12, 28), make_colour_rgb(66, 8, 24), make_colour_rgb(6, 40, 26)],
            words: ["SANTA", "CAROL", "HOLLY", "BELLS", "GIFTS", "SNOWY", "MERRY", "ANGEL", "CANDY", "FROST", "SCARF", "ELVES", "SKATE", "BERRY"],
            wrong: 5, most: 3, life: 600, mango: true, half: [], solids: [], gaps: [], flowers: [], vowels: false, treats: false, river: 0, notice: "", bees: 0, queen: false, shroom: "", house: undefined,
            // (Nothing under the vines and the beam: Mango climbs there.)
            ledges: [[4.5, 9.5, 338], [15.5, 20.5, 338], [4.5, 6.5, 258], [10, 15, 258], [18.5, 20.5, 258], [5, 9, 178], [16, 20, 178], [11, 14, 112]],
        },
        {
            name: "THE HOLIDAY HIVE", hint: "A bee's sting sends you back to the start. The magic mushroom makes you fast!",
            find: "FIND THE SWEET WORD", zoom: 1, back: "hive", brick: spr_xmas_comb, wall: spr_xmas_wall3,
            shade: [make_colour_rgb(118, 56, 10), make_colour_rgb(84, 38, 8), make_colour_rgb(24, 12, 32)],
            words: ["HONEY", "SUGAR", "COOKIE", "GINGER", "MUFFIN", "PASTRY", "WAFFLE", "TREATS", "SPICES", "FUDGE", "CREAM", "CAKES"],
            wrong: 5, most: 3, life: 600, mango: false,
            // A big cell of honeycomb, with a step in the middle of it, and shelves on the walls.
            ledges: [],
            half: [[0, 80, 340], [136, 200, 285], [216, 280, 225], [120, 184, 165], [0, 64, 110], [0, 32, 235], [272, 336, 318], [272, 336, 140]],
            solids: [], gaps: [[192, 288], [512, 608]], flowers: [], vowels: false, treats: false, river: 0, notice: "", bees: 3, queen: false, shroom: "magic", house: undefined,
        },
        {
            name: "THE GINGERBREAD HOUSE", hint: "The hot pepper-mushroom gives you a giant tongue for a while!",
            find: "FIND THE TASTY WORD", zoom: 1.25, back: "candy", brick: spr_xmas_cookie, wall: spr_xmas_wall4,
            shade: [make_colour_rgb(110, 54, 20), make_colour_rgb(78, 36, 14), make_colour_rgb(14, 60, 66)],
            words: ["NUTMEG", "RAISIN", "ALMOND", "CLOVES", "TOFFEE", "SPONGE", "WALNUT", "PUDDING", "CARAMEL", "TRUFFLE"],
            wrong: 5, most: 2, life: 600, mango: false,
            // The house: its roof in two steps, its floor and the sills of its doors. On both sides of it the
            // platforms go up from the ground: from the lowest a jump leads to the door.
            ledges: [],
            half: [[0, 128, 150], [112, 240, 210], [176, 208, 342], [0, 208, 400],
                   [300, 364, 440], [356, 420, 350], [276, 340, 262], [356, 420, 170]],
            solids: [[0, 128, 150, 182, 2], [96, 128, 150, 230, 2], [112, 240, 210, 230, 2], [176, 208, 210, 262, 2], [176, 208, 342, 400, 2], [0, 208, 400, 432, 2]],
            gaps: [], flowers: [[0, 400, 1]], vowels: true, treats: false, river: 0, notice: "vowel", bees: 4, queen: false, shroom: "pepper",
            house: { half: 176, top: 230, floor: 400, hive: 182 },
        },
        {
            name: "THE NIGHTMARE BEFORE HISSMAS", hint: "Don't fall in the chocolate: a hungry worm lives there!",
            find: "FIND THE SPOOKY WORD", zoom: 1.5, back: "nightmare", brick: spr_xmas_choc, wall: spr_xmas_wall5,
            shade: [make_colour_rgb(58, 28, 16), make_colour_rgb(38, 17, 10), make_colour_rgb(18, 10, 34)],
            words: ["PUMPKIN", "LANTERN", "SHADOW", "MONSTER", "COBWEB", "NOUGAT", "BROWNIE", "COSTUME", "PHANTOM", "SPIDER", "WITCHES", "POTION"],
            wrong: 5, most: 3, life: 600, mango: false,
            // The crooked tree: its root is a bridge over the river, and its branches are platforms. (The worm comes
            // up between the root and the banks, and the lowest branch is just over it.) By each wall, a block of
            // chocolate and shelves going up.
            ledges: [],
            half: [[0, 64, 560, 2], [48, 176, 470, 2], [32, 96, 385, 2], [128, 256, 300, 2], [0, 80, 215, 2], [176, 240, 150, 2],
                   [304, 368, 560], [408, 504, 475], [288, 352, 400], [440, 504, 320], [336, 400, 240], [440, 504, 150]],
            solids: [[304, 368, 560, 643, 3]],
            gaps: [], flowers: [], vowels: false, treats: true, river: 144, notice: "trick", bees: 0, queen: false, shroom: "pepper", house: undefined,
        },
        {
            name: "THE FROSTY GARDEN", hint: "The letters are in the flowers. Mind the bees, and flee from their Queen!",
            find: "FIND THE GARDEN WORD", zoom: 1.5, back: "spring", brick: spr_xmas_turf, wall: spr_xmas_wall2,
            shade: [make_colour_rgb(58, 36, 24), make_colour_rgb(40, 24, 18), make_colour_rgb(34, 24, 72)],
            words: ["SPRING", "GARDEN", "FLOWER", "WREATH", "CANDLE", "WINTER", "FROSTY", "CHERRY", "PETALS", "NECTAR", "SLEIGH", "TINSEL"],
            wrong: 6, most: 3, life: 720, mango: false,
            // The tulip in the middle: its leaves, its stem and its cup, which is open at the top. The way up
            // winds from side to side on little pieces of turf, under the gaps.
            ledges: [],
            half: [[16, 112, 550], [0, 144, 450, 1], [112, 208, 340, 1], [0, 64, 240], [96, 160, 170],
                   [184, 248, 550], [312, 376, 505], [248, 312, 400], [440, 504, 405], [312, 376, 300], [440, 504, 215], [328, 392, 160]],
            solids: [[0, 16, 450, 643, 0], [112, 144, 340, 450, 1]],
            gaps: [[352, 456], [744, 848]],
            flowers: [[0, 450, 1], [0, 240, 0], [330, 643, 1], [472, 405, 1], [360, 160, 0], [70, 550, 0], [280, 400, 0]],
            vowels: false, treats: false, river: 0, notice: "", bees: 5, queen: true, shroom: "both", house: undefined,
        },
    ];
    return _all;
}

/// A word for level _at, at random, but not the last one again.
function xmas_word_pick(_at)
{
    var _words = xmas_word_levels()[_at].words, _word = "";
    do { _word = _words[irandom(array_length(_words) - 1)]; } until (_word != obj_game.xmas.contest_last);
    obj_game.xmas.contest_last = _word;
    return _word;
}

/// Starts a contest (obj_game) in level _at (0 is the first), from its card (_fresh: nobody has won a level yet)
/// or after another.
function xmas_word_start(_at = 0, _fresh = true)
{
    with (obj_game)
    {
        if (_fresh) xmas.word_won = [];
        xmas.contest = new HissWord(character, _at, xmas_word_pick(_at));
        state = "xword";
        xmas_games_music(1.06);
    }
}

/// After a contest: on to the next level, and after the last one the champion.
function xmas_word_next()
{
    var _c = obj_game.xmas.contest;
    if (_c.is_last()) _c.crown(); else xmas_word_start(_c.level_at + 1, false);
}

function xmas_word_free() { obj_game.xmas.contest = undefined; }

/// How many levels snake _who (0 Peto, 1 Sockee) has won since the first one played.
function xmas_word_wins(_who)
{
    var _n = 0, _won = obj_game.xmas.word_won;
    for (var _i = 0; _i < array_length(_won); _i++) if (_won[_i].who == _who) _n++;
    return _n;
}

/// The Wordsolver Champion: the snake with the most levels, or with as many each (which only happens if they didn't
/// start with level 1), the one that won the last level.
function xmas_word_champion()
{
    var _a = xmas_word_wins(0), _b = xmas_word_wins(1);
    return (_a == _b) ? array_last(obj_game.xmas.word_won).who : ((_a > _b) ? 0 : 1);
}

/// One step of the state "xword" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_word_step(_menu, _pause)
{
    if (!is_undefined(xmas_event_online())) { xmas_word_net_step(_menu, _pause); return; }
    var _c = obj_game.xmas.contest;
    if (_c.crown_t > 0)
    {
        _c.step_champion();
        if (_c.crown_t < CROWN_ROLL + 90 || !(_menu.ok || _menu.back)) return;
        obj_game.play_sfx(obj_game.sfx.select);
        xmas_word_free();
        xmas_games_back();
        return;
    }
    // (Nobody leaves before the champion is known: after the last level Esc goes on too.)
    if (_c.phase == "over" && _c.over_t > 70 && _c.is_last() && _menu.back) { _c.crown(); return; }
    xmas_event_step(_c, _menu, _pause, xmas_word_next, xmas_word_free);
}

/// Draws the contest over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_word_draw() { obj_game.xmas.contest.draw(); }

/// A contest. _first: player 1's snake (0 Peto, 1 Sockee); _at: which of xmas_word_levels.
function HissWord(_first, _at, _word) : HissEvent() constructor
{
    level_at = _at;
    level = xmas_word_levels()[_at];
    zoom = level.zoom;
    view_w = WORD_W * zoom;     // the level's size, and its edges: the walls, the strip and the floor
    view_h = WORD_H * zoom;
    wall_l = WORD_LEFT * zoom;
    wall_r = WORD_RIGHT * zoom;
    roof = WORD_TOP * zoom;
    floor_y = view_h - 32;
    word = _word;
    end_t = 0;                  // steps since the word was found
    crown_t = 0;                // steps since the champion's page began (after the last level)
    turn = irandom(1);          // whose missing letter comes next
    next_t = 10;                // steps until the next letter
    last_n = 0;                 // how many there were in the last step
    honeys = [];                // snow-honey flying: { x, y, vx, vy, age }
    // Where he is on his way (0 at the foot of the left vine), where he's going, how long he rests there,
    // and his throw: steps until he aims, aims for, and shows the throw; whose turn it is to be hit.
    mango = { s: 60, to: 400, rest: 0, throw_t: 200, aim_t: 0, show_t: 0, target: irandom(1), x: 0, y: 0, face: 1, roof: false };
    letters = [];               // on the screen: { ch, x, y, hx, by, bob, age, by_pid (whose tongue has it, or -1), pull }
    flowers = [];               // { x, y (the ground), foot, tall, col, state (shut, stir, open, shutting), t, letter }
    // way: the points it flies by, and at: which of them it's on its way to. t: steps until it goes elsewhere.
    bees = [];                  // { x, y, vx, vy, way, at, t, stay, leaving, face, guard (it stays in the house), grow }
    house = level.house;
    bee_t = is_undefined(house) ? 60 : HIVE_FIRST;      // steps until the next one comes in
    // state: away, coming (its gap glows), hunt, aim, dash, leave. gap: where she comes in.
    queen = { state: "away", t: 0, visits: 0, x: 0, y: 0, vx: 0, vy: 0, face: 1, ang: 0, rest: 0, stay: 0, gap: 0, target: 0 };
    vowel_idle = false;         // whether the last vowel helped nobody
    notice_t = (level.notice != "") ? WORD_NOTICE : 0;      // steps left of the notice before the start
    river = level.river;
    treats = [];                // the pumpkins: { x, y (the ground), trick, t, open }
    trick_last = true;          // whether the last one had a ghost in it
    ghosts = [];                // { x, y, vx, vy, way, at, t, face, target }
    ghost_room = undefined;     // where a ghost fits (see room_for)
    // state: down, warn (it bubbles), up, stay, sink. up: how far it's out (0 to 1); side: left -1 or right 1.
    worm = { state: "down", t: 0, wait: WORM_EVERY, side: 1, up: 0 };
    shroom = undefined;         // the magic mushroom (or the pepper one): { x, y, hx, hy, kind, age, by_pid, pull }
    shroom_next = (level.shroom == "both") ? "pepper" : level.shroom;      // the kind that comes next
    shroom_t = SHROOM_FIRST;    // steps until it comes
    shroom_spots = [];          // where it can: [x, y]
    flying = [];                // on their way to a word: { ch, x, y, pid, slot, age }
    ledges = [];                // { x1, x2, y, brick, shade, look }; the floor is the last (with a river: the last two)
    solids = [];                // { x1, x2, y1, y2, look }
    roofs = [];                 // the pieces of a closed roof, like ledges
    ceil_y = roof + ((array_length(level.gaps) > 0) ? 26 : 14);     // how high a snake's head can go
    blocks = [];                // what no enemy flies through: [x1, y1, x2, y2]
    bee_room = undefined;       // where a bee fits (see room_for)
    spots = [];                 // where a letter can appear: [x, y]
    wrong = [];                 // the wrong letters of this contest
    snakes = [];

    for (var _i = 0; _i < array_length(level.ledges); _i++)
    {
        var _l = level.ledges[_i];
        array_push(ledges, { x1: _l[0] * TILE, x2: _l[1] * TILE, y: _l[2], brick: level.brick, shade: level.shade, look: 0 });
    }
    // Both sides of the middle (or one, across it).
    var _mid = view_w / 2;
    var _bricks = [level.brick, spr_xmas_petal, spr_xmas_bark];
    var _shades = [level.shade, [make_colour_rgb(120, 22, 72), make_colour_rgb(86, 12, 52)], [make_colour_rgb(38, 22, 40), make_colour_rgb(24, 13, 28)]];
    for (var _i = 0; _i < array_length(level.half); _i++)
    {
        var _l = level.half[_i], _look = (array_length(_l) > 3) ? _l[3] : 0;
        for (var _k = (_l[0] == 0) ? 1 : -1; _k <= 1; _k += 2)
        {
            var _x1 = (_l[0] == 0) ? _mid - _l[1] : _mid + min(_k * _l[0], _k * _l[1]);
            array_push(ledges, { x1: _x1, x2: _mid + max(_k * _l[0], _k * _l[1]), y: _l[2], brick: _bricks[_look], shade: _shades[_look], look: _look });
        }
    }
    for (var _i = 0; _i < array_length(level.solids); _i++)
    {
        var _l = level.solids[_i];
        for (var _k = (_l[0] == 0) ? 1 : -1; _k <= 1; _k += 2)
        {
            var _x1 = (_l[0] == 0) ? _mid - _l[1] : _mid + min(_k * _l[0], _k * _l[1]);
            array_push(solids, { x1: _x1, x2: _mid + max(_k * _l[0], _k * _l[1]), y1: _l[2], y2: _l[3], look: _l[4] });
        }
    }
    if (river > 0) array_push(ledges, { x1: wall_l, x2: _mid - river, y: floor_y, brick: level.brick, shade: level.shade, look: 0 });
    array_push(ledges, { x1: (river > 0) ? _mid + river : wall_l, x2: wall_r, y: floor_y, brick: level.brick, shade: level.shade, look: 0 });
    if (array_length(level.gaps) > 0)
    {
        var _x = wall_l;
        for (var _i = 0; _i <= array_length(level.gaps); _i++)
        {
            var _last = _i == array_length(level.gaps);
            array_push(roofs, { x1: _x, x2: _last ? wall_r : level.gaps[_i][0], y: roof, brick: level.brick, shade: level.shade });
            if (!_last) _x = level.gaps[_i][1];
        }
    }

    for (var _i = 0; _i < 2; _i++)
    {
        var _s = (_i == 0) ? 1 : -1;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : 1 - _first,
            x: (_i == 0) ? wall_l + 60 : wall_r - 60, y: floor_y - 12, vx: 0, vy: 0,
            facing: _s, ground: true, coyote: 0, buffer: 0,
            tongue_t: 0, tongue_len: 0, tongue_max: WORD_TONGUE, blink: 0, honey_t: 0, honey_cd: 0,
            out_t: 0, out_x: 0, out_y: 0, safe_t: 0,            // stung: steps left of its flight back, from where, and then safe
            fast_t: 0, long_t: 0,                   // steps left of the magic mushroom, and of the pepper one
            swap_t: 0, swap_cd: 0, dipped: false,   // a ghost's touch: steps left, then safe; and covered in chocolate
            len: 5, segs: [],                       // its body: how many pieces, and where they are
            got: "",                                // the letters of the word it has
            shown: array_create(string_length(_word), 0),       // each place of its word: 0 empty, then steps since it was filled
            note: "", note_t: 0, note_col: c_white,
        };
        for (var _k = 1; _k <= BODY_MAX; _k++) array_push(_p.segs, [_p.x - _s * _k * 11, _p.y + 4]);
        _p.home_x = _p.x;
        _p.home_y = _p.y;
        array_push(snakes, _p);
    }
    for (var _i = 0; _i < array_length(level.flowers); _i++)
    {
        var _f = level.flowers[_i];
        for (var _k = (_f[0] == 0) ? 1 : -1; _k <= 1; _k += 2)
        {
            array_push(flowers, { x: view_w / 2 + _k * _f[0], y: _f[1], tall: _f[2] == 1, foot: _f[1] - ((_f[2] == 1) ? 44 : 1), col: array_length(flowers) mod 5, state: "shut", t: FLOWER_REST, letter: undefined });
        }
    }

    // (These two are different online: see HissWordOnline.)
    /// True if snake _p is played on this PC: only then do things here touch it.
    static here = function(_p) { return true; };
    /// The key set snake _p plays with, and what is pressed.
    static key_set = function(_p) { return control_set(_p.pid, 2); };
    static controls = function(_p) { return read_controls(_p.pid, 2); };

    /// True if a letter at (_x, _y) would be clear of every platform.
    static clear_spot = function(_x, _y)
    {
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            var _l = ledges[_i];
            if (_x > _l.x1 - 22 && _x < _l.x2 + 22 && _y > _l.y - 18 && _y < _l.y + WORD_BRICK + 26) return false;
        }
        for (var _i = 0; _i < array_length(solids); _i++)
        {
            var _l = solids[_i];
            if (_x > _l.x1 - 22 && _x < _l.x2 + 22 && _y > _l.y1 - 18 && _y < _l.y2 + 22) return false;
        }
        return _y > roof + 20;
    };

    static build = function()
    {
        // On every platform, and a hop above it where there's room; but not in the house, nor in its doors.
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            if (!is_undefined(house) && ledges[_i].y > house.top && ledges[_i].y <= house.floor && abs(ledges[_i].x1 + ledges[_i].x2 - view_w) < house.half * 2 + 64) continue;
            var _l = ledges[_i], _n = (_l.x2 - _l.x1 - 48) div 28;
            for (var _k = 0; _k <= _n; _k++)
            {
                var _x = (_l.x1 + _l.x2) / 2 + (_k - _n / 2) * 28;
                array_push(spots, [_x, _l.y - 21]);
                if (clear_spot(_x, _l.y - 68)) array_push(spots, [_x, _l.y - 68]);
                // (The mushroom doesn't grow under a flower, in a block, nor where a snake starts.)
                var _free = _l.y != floor_y || min(abs(_x - snakes[0].home_x), abs(_x - snakes[1].home_x)) > 130;
                for (var _j = 0; _j < array_length(flowers); _j++) if (flowers[_j].y == _l.y && abs(flowers[_j].x - _x) < 56) _free = false;
                for (var _j = 0; _j < array_length(solids); _j++) if (_x > solids[_j].x1 - 24 && _x < solids[_j].x2 + 24 && _l.y > solids[_j].y1 && _l.y <= solids[_j].y2) _free = false;
                if (_free) array_push(shroom_spots, [_x, _l.y]);
            }
        }
        var _bag = [];
        var _abc = "ABCDEFGHIKLMNOPRSTUWY";
        for (var _i = 1; _i <= string_length(_abc); _i++) if (!word_has_letter(word, string_char_at(_abc, _i)) && !(level.vowels && is_vowel(string_char_at(_abc, _i)))) array_push(_bag, string_char_at(_abc, _i));
        _bag = array_shuffle(_bag);
        for (var _i = 0; _i < level.wrong; _i++) array_push(wrong, _bag[_i]);
        // (With the sides in shadow; and nothing gets over the roof.)
        for (var _i = 0; _i < array_length(ledges); _i++) { var _l = ledges[_i]; if (_l.y != floor_y) array_push(blocks, [_l.x1, _l.y, _l.x2 + 9, _l.y + WORD_BRICK + 9]); }
        for (var _i = 0; _i < array_length(solids); _i++) { var _l = solids[_i]; array_push(blocks, [_l.x1, _l.y1, _l.x2 + 8, _l.y2]); }
        for (var _i = 0; _i < array_length(roofs); _i++) { var _l = roofs[_i]; array_push(blocks, [_l.x1, roof - 300, _l.x2, roof + WORD_BRICK + 9]); }
        if (level.bees > 0) bee_room = room_for(BEE_SIDE, BEE_UP, BEE_DOWN);
        if (level.treats) ghost_room = room_for(GHOST_SIDE, GHOST_UP, GHOST_DOWN);
        if (!level.vowels) return;
        // (Before the start its flower is open, with an A in it.)
        var _f = flowers[0];
        _f.state = "open";
        _f.t = 20;
        _f.letter = { ch: "A", x: _f.x, y: _f.foot - 20, hx: _f.x, by: _f.foot - 20, bob: 0, age: WORD_POP, by_pid: -1, pull: 0 };
        letters = [_f.letter];
    };

    /// The notice, before the countdown, until it's over or somebody jumps.
    static step_notice = function()
    {
        if (t == 1) sound("guard");
        if (--notice_t > 0 && (t < 90 || !(controls(snakes[0]).jump_pressed || controls(snakes[1]).jump_pressed))) return;
        if (level.vowels)
        {
            var _f = flowers[0];
            puff(_f.x, _f.foot - 20, 14, flower_colour(_f), 2.4);
            letters = [];
            _f.letter = undefined;
            _f.state = "shut";
            _f.t = FLOWER_REST;
        }
        notice_t = 0;
        t = 0;
        sound("pop");
    };

    // ---------- The letters ----------

    static on_screen = function(_ch)
    {
        for (var _i = 0; _i < array_length(letters); _i++) if (letters[_i].ch == _ch) return true;
        return false;
    };

    /// One of _list that isn't on the screen, at random ("" if there's none).
    static pick_new = function(_list)
    {
        var _free = [];
        for (var _i = 0; _i < array_length(_list); _i++) if (!on_screen(_list[_i])) array_push(_free, _list[_i]);
        return (array_length(_free) == 0) ? "" : _free[irandom(array_length(_free) - 1)];
    };

    static is_vowel = function(_ch) { return string_pos(_ch, "AEIOU") > 0; };

    /// The letters of the word that aren't in _got. Where the vowels only come in the flower: without them, or
    /// (_vowels) only them.
    static needs = function(_got, _vowels = false)
    {
        var _all = word_hidden_letters(word, _got), _list = [];
        if (!level.vowels) return _all;
        for (var _i = 0; _i < array_length(_all); _i++) if (is_vowel(_all[_i]) == _vowels) array_push(_list, _all[_i]);
        return _list;
    };

    /// The next vowel in the flower: one that a snake needs, and rather one that both do; or now and then
    /// one that helps nobody.
    static next_vowel = function()
    {
        var _list = array_concat(needs(snakes[0].got, true), needs(snakes[1].got, true)), _rest = [];
        for (var _i = 1; _i <= 5; _i++) if (!array_contains(_list, string_char_at("AEIOU", _i))) array_push(_rest, string_char_at("AEIOU", _i));
        vowel_idle = array_length(_rest) > 0 && (array_length(_list) == 0 || (!vowel_idle && random(1) < VOWEL_IDLE));
        if (vowel_idle) _list = _rest;
        return _list[irandom(array_length(_list) - 1)];
    };

    /// How many letters are about, with those that are about to come and the pumpkins (the flower of the vowels doesn't count).
    static about = function()
    {
        if (!level.vowels) return array_length(letters) + stirring() + array_length(treats);
        var _n = 0;
        for (var _i = 0; _i < array_length(letters); _i++) if (!is_vowel(letters[_i].ch)) _n++;
        return _n;
    };

    /// The next letter to appear. There are only two or three at once, so first comes one that both
    /// snakes need, to fight over; then one for a snake with nothing it needs on the screen. After that
    /// it can be a letter that helps nobody, but never two of those at a time.
    static next_letter = function()
    {
        turn = 1 - turn;
        var _needs = [needs(snakes[0].got), needs(snakes[1].got)];
        var _both = [], _there = false, _idle = false;
        for (var _i = 0; _i < array_length(_needs[0]); _i++) if (array_contains(_needs[1], _needs[0][_i])) array_push(_both, _needs[0][_i]);
        for (var _i = 0; _i < array_length(_both); _i++) if (on_screen(_both[_i])) _there = true;
        if (array_length(_both) > 0 && !_there) return pick_new(_both);
        for (var _i = 0; _i < 2; _i++)
        {
            var _need = _needs[(turn + _i) mod 2];
            _there = false;
            for (var _k = 0; _k < array_length(_need); _k++) if (on_screen(_need[_k])) _there = true;
            if (!_there && array_length(_need) > 0) return pick_new(_need);
        }
        for (var _i = 0; _i < array_length(letters); _i++) if (!array_contains(_needs[0], letters[_i].ch) && !array_contains(_needs[1], letters[_i].ch)) _idle = true;
        var _ch = "";
        if (_idle || random(1) < 0.4) _ch = pick_new(_needs[turn]);
        else if (random(1) < 0.2) _ch = pick_new(needs(""));
        return (_ch != "" || _idle) ? _ch : pick_new(wrong);
    };

    /// Puts letter _ch somewhere free: not right by a snake, and about as far from one as from the other.
    static put_letter = function(_ch)
    {
        var _a = snakes[0], _b = snakes[1], _best = undefined, _score_best = 100000;
        repeat (12)
        {
            var _s = spots[irandom(array_length(spots) - 1)];
            var _da = point_distance(_s[0], _s[1], _a.x, _a.y), _db = point_distance(_s[0], _s[1], _b.x, _b.y);
            if (min(_da, _db) < 90) continue;
            var _free = true;
            for (var _i = 0; _i < array_length(letters); _i++) if (point_distance(_s[0], _s[1], letters[_i].x, letters[_i].y) < 64) _free = false;
            if (!_free) continue;
            var _off = abs(_da - _db) + random(140);
            if (_off < _score_best) { _score_best = _off; _best = _s; }
        }
        if (is_undefined(_best)) return false;
        array_push(letters, { ch: _ch, x: _best[0], y: _best[1], hx: _best[0], by: _best[1], bob: random(6), age: 0, by_pid: -1, pull: 0 });
        return true;
    };

    static step_letters = function()
    {
        // (A flower that is about to open counts too.)
        var _garden = array_length(flowers) > 0 && !level.vowels;
        if (array_length(flowers) > 0) step_flowers();
        if (level.treats) step_treats();
        var _n = about();
        if (_n < last_n) next_t = WORD_EVERY;       // (one was taken, or went: a moment without)
        if (--next_t <= ((_n < 2) ? 0 : -WORD_THIRD) && _n < level.most)
        {
            var _ch = (_garden || level.treats) ? "" : next_letter();
            // (No room for it just now: soon again.)
            if (level.treats ? put_treat() : (_garden ? stir_flower() : (_ch == "" || put_letter(_ch)))) next_t = WORD_EVERY; else next_t += 10;
        }
        last_n = about();
        for (var _i = array_length(letters) - 1; _i >= 0; _i--)
        {
            var _l = letters[_i];
            _l.age++;
            _l.bob += 0.06;
            if (_l.by_pid < 0)
            {
                _l.y = _l.by + sin(_l.bob) * 3;
                if (_l.age > level.life) { puff(_l.x, _l.y, 6, make_colour_rgb(150, 190, 255), 1.6); array_delete(letters, _i, 1); }
                continue;
            }
            // On a tongue: into the mouth.
            var _p = snakes[_l.by_pid], _mx = mouth_x(_p), _my = _p.y + 6;
            _l.x = lerp(_l.x, _mx, 0.3);
            _l.y = lerp(_l.y, _my, 0.3);
            if (++_l.pull > 14 || point_distance(_l.x, _l.y, _mx, _my) < 10) { array_delete(letters, _i, 1); take(_p, _l); }
        }
    };

    /// Snake _p has taken letter _l.
    static take = function(_p, _l)
    {
        if (winner >= 0) return;
        var _other = snakes[1 - _p.pid];
        if (word_has_letter(word, _l.ch) && !letter_is_guessed(_p.got, _l.ch))
        {
            _p.got += _l.ch;
            _p.len = min(BODY_MAX, _p.len + 1);
            sound("right");
            puff(_l.x, _l.y, 18, make_colour_rgb(80, 255, 120), 3);
            for (var _i = 1; _i <= string_length(word); _i++)
            {
                if (string_char_at(word, _i) == _l.ch) array_push(flying, { ch: _l.ch, x: _l.x / zoom, y: _l.y / zoom, pid: _p.pid, slot: _i - 1, age: 0 });
            }
            if (word_is_solved(word, _p.got))
            {
                winner = _p.pid;
                xmas_games_won(_p.who);
                array_push(obj_game.xmas.word_won, { at: level_at, who: _p.who });
                sound("boss_win");
                _p.note_t = 0;
                _other.note_t = 0;
                _p.honey_t = 0;
                honeys = [];
            }
            return;
        }
        // Nothing for this snake; but it may be one that the other needs.
        if (word_has_letter(word, _l.ch) && !letter_is_guessed(_other.got, _l.ch))
        {
            sound("snip");
            puff(_l.x, _l.y, 12, make_colour_rgb(255, 220, 60), 2.6);
            tell(_p, "DENIED!", make_colour_rgb(255, 230, 120));
            return;
        }
        sound("pop");
        puff(_l.x, _l.y, 10, make_colour_rgb(150, 160, 200), 2.2);
        if (!word_has_letter(word, _l.ch)) tell(_p, "NO " + _l.ch, make_colour_rgb(190, 200, 235), 45);
        else tell(_p, "GOT " + _l.ch, make_colour_rgb(190, 200, 235), 45);
    };

    // ---------- Mango and his snow-honey ----------

    /// How long his way is: up one vine, along the beam and down the other vine.
    static mango_way = function() { return (MANGO_LOW - MANGO_HIGH) * 2 + wall_r - wall_l - MANGO_IN * 2; };

    /// Puts him where he is on his way: on a vine or under the beam.
    static place_mango = function()
    {
        var _m = mango, _up = MANGO_LOW - MANGO_HIGH, _x1 = wall_l + MANGO_IN, _x2 = wall_r - MANGO_IN;
        _m.roof = _m.s > _up && _m.s < _up + _x2 - _x1;
        _m.x = clamp(_x1 + _m.s - _up, _x1, _x2);
        _m.y = MANGO_HIGH + max(0, _up - _m.s, _m.s - _up - (_x2 - _x1));
        if (!_m.roof) _m.face = (_m.s <= _up) ? 1 : -1;
    };

    static step_mango = function()
    {
        var _m = mango, _way = mango_way();
        _m.throw_t--;
        if (_m.show_t > 0) { _m.show_t--; return; }
        if (_m.aim_t > 0)
        {
            var _p = snakes[_m.target];
            if (_m.roof && abs(_p.x - _m.x) > 8) _m.face = sign(_p.x - _m.x);
            if (--_m.aim_t > 0) return;
            throw_honey(_p);
            _m.show_t = 18;
            _m.throw_t = MANGO_WAIT + irandom(MANGO_WAIT / 2);
            return;
        }
        if (_m.throw_t <= 0)
        {
            // The snakes take turns to be thrown at; not one that is stuck, or was a moment ago.
            _m.target = 1 - _m.target;
            if (!can_stick(snakes[_m.target])) _m.target = 1 - _m.target;
            if (can_stick(snakes[_m.target])) { _m.aim_t = MANGO_AIM; sound("charge"); return; }
            _m.throw_t = 20;
        }
        if (_m.s == _m.to)
        {
            if (_m.rest-- > 0) return;
            _m.to = irandom(_way);
            if (abs(_m.to - _m.s) < 150) _m.to = (_m.s < _way / 2) ? _m.s + 260 : _m.s - 260;
            _m.rest = 15 + irandom(40);
        }
        var _d = sign(_m.to - _m.s);
        _m.s = approach(_m.s, _m.to, MANGO_SPEED);
        place_mango();
        if (_m.roof && _d != 0) _m.face = _d;
    };

    /// He throws at snake _p, where it will be in a moment (as in obj_monkey).
    static throw_honey = function(_p)
    {
        var _x = mango.x + mango.face * 20, _y = mango.y - 6, _grav = 0.3;
        var _t = clamp(point_distance(_x, _y, _p.x, _p.y) / 7, 30, 90);
        array_push(honeys, { x: _x, y: _y, vx: (_p.x + _p.vx * 12 - _x) / _t, vy: (_p.y - _y - 0.5 * _grav * _t * _t) / _t, age: 0 });
        sound("throw_");
    };

    static can_stick = function(_p) { return _p.honey_t == 0 && _p.honey_cd == 0; };

    static step_honeys = function()
    {
        for (var _i = array_length(honeys) - 1; _i >= 0; _i--)
        {
            var _h = honeys[_i], _gone = false;
            _h.age++;
            _h.vy += 0.3;
            _h.x += _h.vx;
            _h.y += _h.vy;
            if (_h.age mod 3 == 0) puff(_h.x, _h.y, 1, c_white, 0.8);
            // Whichever snake it meets; or the floor, or a wall.
            _gone = honey_meets(_h);
            if (!_gone && (_h.y + 7 > floor_y || _h.x < wall_l + 8 || _h.x > wall_r - 8))
            {
                puff(_h.x, _h.y, 8, make_colour_rgb(255, 200, 70), 2);
                puff(_h.x, _h.y, 6, c_white, 2);
                _gone = true;
            }
            if (_gone) array_delete(honeys, _i, 1);
        }
    };

    /// Snow-honey _h sticks to the snake it meets. True if it did.
    static honey_meets = function(_h)
    {
        for (var _k = 0; _k < 2; _k++)
        {
            var _p = snakes[_k];
            if (here(_p) && abs(_h.x - _p.x) < 19 && abs(_h.y - _p.y) < 20 && can_stick(_p)) { stick(_p); return true; }
        }
        return false;
    };

    /// Snake _p is stuck where it lands.
    static stick = function(_p)
    {
        _p.honey_t = HONEY_STUCK;
        _p.tongue_t = 0;
        _p.tongue_len = 0;
        _p.buffer = 0;
        _p.vx = 0;
        sound("slurp");
        sound("squelch");
        puff(_p.x, _p.y - 4, 12, make_colour_rgb(255, 200, 70), 2.6);
        puff(_p.x, _p.y - 4, 10, c_white, 2.6);
    };

    // ---------- The garden: its flowers, winter-bees and magic mushroom ----------

    /// How many flowers are about to open.
    static stirring = function()
    {
        var _n = 0;
        for (var _i = 0; _i < array_length(flowers); _i++) if (flowers[_i].state == "stir") _n++;
        return _n;
    };

    /// A flower that is shut begins to stir: any of them, but rather one about as far from one snake as
    /// from the other. False if none can yet.
    static stir_flower = function()
    {
        var _best = undefined, _score_best = 100000;
        for (var _i = 0; _i < array_length(flowers); _i++)
        {
            var _f = flowers[_i];
            if (_f.state != "shut" || _f.t < FLOWER_REST) continue;
            var _off = abs(point_distance(_f.x, _f.y, snakes[0].x, snakes[0].y) - point_distance(_f.x, _f.y, snakes[1].x, snakes[1].y)) + random(320);
            if (_off < _score_best) { _score_best = _off; _best = _f; }
        }
        if (is_undefined(_best)) return false;
        _best.state = "stir";
        _best.t = 0;
        sound("rattle");
        return true;
    };

    static step_flowers = function()
    {
        for (var _i = 0; _i < array_length(flowers); _i++)
        {
            var _f = flowers[_i];
            _f.t++;
            if (_f.state == "stir")
            {
                if (_f.t mod 9 == 0) puff(_f.x + random_range(-12, 12), _f.foot - 20, 1, flower_colour(_f), 1.2);
                if (_f.t < FLOWER_STIR) continue;
                var _ch = level.vowels ? next_vowel() : next_letter(), _y = _f.foot - 20;
                if (_ch == "") _ch = pick_new(wrong);
                _f.letter = { ch: _ch, x: _f.x, y: _y, hx: _f.x, by: _y, bob: 0, age: 0, by_pid: -1, pull: 0 };
                array_push(letters, _f.letter);
                _f.state = "open";
                _f.t = 0;
                sound("guard");
                puff(_f.x, _y, 10, flower_colour(_f), 2.2);
            }
            else if (_f.state == "open" && !array_contains(letters, _f.letter))
            {
                // Its letter was taken, or has been there long enough.
                _f.state = "shutting";
                _f.t = (_f.letter.age > level.life) ? 0 : -FLOWER_EMPTY;
                _f.letter = undefined;
            }
            else if (_f.state == "shutting" && _f.t >= FLOWER_SHUT) { _f.state = "shut"; _f.t = 0; }
            else if (_f.state == "shut" && level.vowels && _f.t >= VOWEL_REST) { _f.state = "stir"; _f.t = 0; sound("rattle"); }
        }
    };

    // ---------- The nightmare: its pumpkins, ghosts and worm ----------

    /// A pumpkin grows somewhere on a platform: not right by a snake, and about as far from one as from the other.
    static put_treat = function()
    {
        var _best = undefined, _score_best = 100000;
        repeat (14)
        {
            var _s = shroom_spots[irandom(array_length(shroom_spots) - 1)], _free = true;
            var _da = point_distance(_s[0], _s[1], snakes[0].x, snakes[0].y), _db = point_distance(_s[0], _s[1], snakes[1].x, snakes[1].y);
            if (min(_da, _db) < 110) continue;
            for (var _i = 0; _i < array_length(treats); _i++) if (point_distance(_s[0], _s[1], treats[_i].x, treats[_i].y) < 130) _free = false;
            for (var _i = 0; _i < array_length(letters); _i++) if (point_distance(_s[0], _s[1], letters[_i].x, letters[_i].y) < 70) _free = false;
            if (!is_undefined(shroom) && point_distance(_s[0], _s[1], shroom.x, shroom.y) < 50) _free = false;
            var _off = abs(_da - _db) + random(200);
            if (_free && _off < _score_best) { _score_best = _off; _best = _s; }
        }
        if (is_undefined(_best)) return false;
        trick_last = !trick_last && random(1) < TREAT_TRICK;
        array_push(treats, { x: _best[0], y: _best[1], trick: trick_last, t: 0, open: false });
        sound("spring");
        puff(_best[0], _best[1] - 8, 8, make_colour_rgb(255, 150, 50), 2);
        return true;
    };

    static step_treats = function()
    {
        for (var _i = array_length(treats) - 1; _i >= 0; _i--)
        {
            var _k = treats[_i];
            _k.t++;
            if (_k.t <= (_k.open ? 18 : TREAT_LIFE)) continue;
            puff(_k.x, _k.y - 18, 8, make_colour_rgb(255, 150, 50), 2);
            array_delete(treats, _i, 1);
        }
    };

    /// True while the pumpkin _k with a trick in it gives itself away.
    static sly = function(_k) { return _k.trick && _k.t > 40 && _k.t mod TRICK_EVERY > TRICK_EVERY - 16; };

    /// A tongue opened pumpkin _k: a letter jumps out, for whoever takes it first; or a ghost, after snake _p.
    static open_treat = function(_k, _p)
    {
        _k.open = true;
        _k.t = 0;
        puff(_k.x, _k.y - 22, 16, make_colour_rgb(255, 170, 60), 3);
        if (_k.trick)
        {
            xmas_sfx("howl");
            array_push(ghosts, { x: _k.x, y: _k.y - 24, vx: 0, vy: 0, way: [], at: 0, t: 0, face: _p.facing, target: _p.pid });
            tell(_p, "TRICK!", make_colour_rgb(190, 255, 120), 60);
            return;
        }
        sound("guard");
        var _ch = next_letter(), _y = _k.y - 42;
        if (_ch == "") _ch = pick_new(wrong);
        array_push(letters, { ch: _ch, x: _k.x, y: _y, hx: _k.x, by: _y, bob: 0, age: 0, by_pid: -1, pull: 0 });
    };

    static can_swap = function(_p) { return _p.swap_t == 0 && _p.swap_cd == 0 && can_sting(_p); };

    /// The ghosts: each flies after the snake that let it out (or the other, while that one is safe).
    static step_ghosts = function()
    {
        for (var _i = array_length(ghosts) - 1; _i >= 0; _i--)
        {
            var _g = ghosts[_i];
            _g.t++;
            if (_g.t > GHOST_STAY) { puff(_g.x, _g.y, 12, c_white, 2); array_delete(ghosts, _i, 1); continue; }
            // (First it rises out of the pumpkin.)
            if (_g.t < 45) { slide(ghost_room, _g, 0, -0.5); continue; }
            if (!can_swap(snakes[_g.target]) && can_swap(snakes[1 - _g.target])) _g.target = 1 - _g.target;
            var _p = snakes[_g.target];
            if (_g.t mod 12 == 0) find_way(ghost_room, _g, clamp(_p.x, wall_l + GHOST_SIDE, wall_r - GHOST_SIDE), min(_p.y - 4, floor_y - GHOST_DOWN));
            fly_way(ghost_room, _g, can_swap(_p) ? GHOST_SPEED : GHOST_SPEED * 0.4, 0.08);
            if (ghost_meets(_g)) array_delete(ghosts, _i, 1);
        }
    };

    /// Ghost _g swaps left and right of the snake it touches. True if it did.
    static ghost_meets = function(_g)
    {
        for (var _k = 0; _k < 2; _k++)
        {
            var _p = snakes[_k];
            if (!here(_p) || !can_swap(_p) || abs(_g.x - _p.x) >= 20 || abs(_g.y - _p.y) >= 22) continue;
            _p.swap_t = GHOST_SWAP;
            sound("growl");
            puff(_p.x, _p.y - 6, 18, make_colour_rgb(190, 255, 120), 3);
            tell(_p, "BOO! LEFT IS RIGHT!", make_colour_rgb(190, 255, 120), 110);
            return true;
        }
        return false;
    };

    static worm_x = function() { return view_w / 2 + worm.side * WORM_OFF; };
    static worm_top = function() { return floor_y + 44 - WORM_HIGH * worm.up; };

    /// The worm: the chocolate bubbles on one side of the tree's root, it shoots up there, looks about and sinks.
    static step_worm = function()
    {
        var _w = worm;
        _w.t++;
        if (_w.state == "down")
        {
            if (--_w.wait > 0) return;
            // Rather on the side of a snake that is near the river.
            _w.side = choose(-1, 1);
            var _p = snakes[irandom(1)];
            if (random(1) < 0.7 && abs(_p.x - view_w / 2) < river + 90 && _p.y > floor_y - 200) _w.side = (_p.x < view_w / 2) ? -1 : 1;
            _w.state = "warn";
            _w.t = 0;
            sound("rattle");
            return;
        }
        if (_w.state == "warn")
        {
            if (_w.t mod 3 == 0) puff(worm_x() + random_range(-22, 22), floor_y + 6, 1, make_colour_rgb(150, 86, 50), 2.4);
            if (_w.t < WORM_WARN) return;
            _w.state = "up";
            _w.t = 0;
            sound("splash");
            puff(worm_x(), floor_y + 2, 22, make_colour_rgb(130, 72, 42), 4);
        }
        worm_rise();
        if (_w.state == "up") { if (_w.t >= 11) { _w.state = "stay"; _w.t = 0; sound("growl"); } }
        else if (_w.state == "stay") { if (_w.t >= WORM_STAY) { _w.state = "sink"; _w.t = 0; } }
        else if (_w.state == "sink" && _w.t >= 26) { _w.state = "down"; _w.wait = WORM_EVERY + irandom(WORM_EVERY); return; }
        worm_meets();
    };

    /// How far the worm is out now.
    static worm_rise = function()
    {
        var _w = worm;
        if (_w.state == "up") _w.up = 1 - sqr(1 - min(1, _w.t / 11));
        else if (_w.state == "stay") _w.up = 1;
        else if (_w.state == "sink") _w.up = 1 - sqr(min(1, _w.t / 26));
        else _w.up = 0;
    };

    /// The worm gets the snakes that are in its way, and sinks. True if it got one.
    static worm_meets = function()
    {
        var _got = false;
        for (var _k = 0; _k < 2; _k++)
        {
            var _p = snakes[_k];
            if (!here(_p) || !can_sting(_p) || worm.up < 0.3 || abs(_p.x - worm_x()) >= 36 || _p.y + 10 < worm_top() + 12) continue;
            sting(_p, "GULP!", "gulp");
            worm_sinks();
            _got = true;
        }
        return _got;
    };

    static worm_sinks = function() { if (worm.state != "sink") { worm.state = "sink"; worm.t = 0; } };

    /// The middle of the gap in the roof nearest to _x.
    static gap_near = function(_x)
    {
        var _best = undefined;
        for (var _i = 0; _i < array_length(level.gaps); _i++)
        {
            var _g = (level.gaps[_i][0] + level.gaps[_i][1]) / 2;
            if (is_undefined(_best) || abs(_g - _x) < abs(_best - _x)) _best = _g;
        }
        return _best;
    };

    static any_gap = function() { var _g = level.gaps[irandom(array_length(level.gaps) - 1)]; return (_g[0] + _g[1]) / 2; };

    /// True if snake _p can be stung now.
    static can_sting = function(_p) { return _p.out_t == 0 && _p.safe_t == 0; };

    // ---------- Flying around things ----------

    /// Where something of a size (_side to each side of its middle, _up and _down) fits: a grid from a little
    /// above the roof down to the floor. free: for each cell, whether it does; cells: those where it does.
    static room_for = function(_side, _up, _down)
    {
        var _r = { side: _side, up: _up, down: _down, nx: (wall_r - wall_l) div FLY_CELL, ny: (floor_y - roof) div FLY_CELL + 4, free: [], cells: [] };
        for (var _k = 0; _k < _r.nx * _r.ny; _k++)
        {
            var _ok = fits(_r, cell_x(_r, _k), cell_y(_r, _k));
            array_push(_r.free, _ok);
            if (_ok) array_push(_r.cells, _k);
        }
        return _r;
    };

    static cell_x = function(_r, _k) { return wall_l + (_k mod _r.nx + 0.5) * FLY_CELL; };
    static cell_y = function(_r, _k) { return floor_y - _r.down - (_r.ny - 1 - _k div _r.nx) * FLY_CELL; };

    /// True if it's clear of everything at (_x, _y).
    static fits = function(_r, _x, _y)
    {
        var _x1 = _x - _r.side, _x2 = _x + _r.side, _y1 = _y - _r.up, _y2 = _y + _r.down;
        if (_x1 < wall_l || _x2 > wall_r || _y2 > floor_y || (_y1 < roof && array_length(roofs) == 0)) return false;
        for (var _i = 0; _i < array_length(blocks); _i++)
        {
            var _b = blocks[_i];
            if (_x2 > _b[0] && _x1 < _b[2] && _y2 > _b[1] && _y1 < _b[3]) return false;
        }
        return true;
    };

    /// True if it can fly straight from one place to the other.
    static straight = function(_r, _x1, _y1, _x2, _y2)
    {
        var _n = ceil(point_distance(_x1, _y1, _x2, _y2) / 8);
        for (var _i = 1; _i <= _n; _i++) if (!fits(_r, lerp(_x1, _x2, _i / _n), lerp(_y1, _y2, _i / _n))) return false;
        return true;
    };

    /// The cell nearest to (_x, _y) where it fits; -1 if there's none near.
    static near_cell = function(_r, _x, _y)
    {
        var _ci = clamp(floor((_x - wall_l) / FLY_CELL), 0, _r.nx - 1), _cj = clamp(_r.ny - 1 - round((floor_y - _r.down - _y) / FLY_CELL), 0, _r.ny - 1);
        if (_r.free[_cj * _r.nx + _ci]) return _cj * _r.nx + _ci;
        var _best = -1, _best_d = 100000;
        for (var _j = max(0, _cj - 7); _j <= min(_r.ny - 1, _cj + 7); _j++) for (var _i = max(0, _ci - 7); _i <= min(_r.nx - 1, _ci + 7); _i++)
        {
            var _k = _j * _r.nx + _i;
            if (!_r.free[_k]) continue;
            var _d = point_distance(_x, _y, cell_x(_r, _k), cell_y(_r, _k));
            if (_d < _best_d) { _best_d = _d; _best = _k; }
        }
        return _best;
    };

    /// Finds the shortest way for _b around everything to (_x, _y), or as near to it as it fits.
    static find_way = function(_r, _b, _x, _y)
    {
        _b.way = [];
        _b.at = 0;
        if (fits(_r, _x, _y) && straight(_r, _b.x, _b.y, _x, _y)) { _b.way = [[_x, _y]]; return; }
        var _from = near_cell(_r, _b.x, _b.y), _to = near_cell(_r, _x, _y);
        if (_from < 0 || _to < 0) return;
        // (Looked for from the end, so each cell knows the next one on the way there.)
        var _next = array_create(_r.nx * _r.ny, -1), _queue = [_to], _head = 0, _free = _r.free, _nx = _r.nx, _all = _r.nx * _r.ny;
        _next[_to] = _to;
        while (_head < array_length(_queue) && _next[_from] < 0)
        {
            var _k = _queue[_head++], _i = _k mod _nx;
            if (_i > 0 && _next[_k - 1] < 0 && _free[_k - 1]) { _next[_k - 1] = _k; array_push(_queue, _k - 1); }
            if (_i < _nx - 1 && _next[_k + 1] < 0 && _free[_k + 1]) { _next[_k + 1] = _k; array_push(_queue, _k + 1); }
            if (_k >= _nx && _next[_k - _nx] < 0 && _free[_k - _nx]) { _next[_k - _nx] = _k; array_push(_queue, _k - _nx); }
            if (_k < _all - _nx && _next[_k + _nx] < 0 && _free[_k + _nx]) { _next[_k + _nx] = _k; array_push(_queue, _k + _nx); }
        }
        if (_next[_from] < 0) return;
        for (var _k = _from; true; _k = _next[_k]) { array_push(_b.way, [cell_x(_r, _k), cell_y(_r, _k)]); if (_k == _to) break; }
    };

    /// Moves _b by (_dx, _dy), but not into anything: it slides along it. Returns how far it got.
    static slide = function(_r, _b, _dx, _dy)
    {
        // (The Queen goes through everything: she has no room.)
        if (is_undefined(_r)) { _b.x += _dx; _b.y += _dy; return; }
        var _x = _b.x, _y = _b.y;
        if (fits(_r, _b.x + _dx, _b.y)) _b.x += _dx; else _b.vx = 0;
        if (fits(_r, _b.x, _b.y + _dy)) _b.y += _dy; else _b.vy = 0;
        return point_distance(_x, _y, _b.x, _b.y);
    };

    /// _b flies towards (_x, _y): it turns gently (_turn: how fast) at up to _speed.
    static fly_to = function(_r, _b, _x, _y, _speed, _turn)
    {
        var _d = point_direction(_b.x, _b.y, _x, _y);
        _b.vx = lerp(_b.vx, lengthdir_x(_speed, _d), _turn);
        _b.vy = lerp(_b.vy, lengthdir_y(_speed, _d), _turn);
        slide(_r, _b, _b.vx, _b.vy);
        if (abs(_b.vx) > 0.4) _b.face = sign(_b.vx);
    };

    /// _b flies on along its way, to the furthest point of it that it can fly straight to. True at the end of it.
    static fly_way = function(_r, _b, _speed, _turn)
    {
        var _n = array_length(_b.way);
        if (_n == 0) return true;
        repeat (4)
        {
            if (_b.at >= _n - 1) break;
            var _p = _b.way[_b.at + 1];
            if (!straight(_r, _b.x, _b.y, _p[0], _p[1])) break;
            _b.at++;
        }
        var _p = _b.way[_b.at];
        // (Drifted behind a corner: it looks for its way again from here.)
        if (t mod 15 == 0 && !straight(_r, _b.x, _b.y, _p[0], _p[1]))
        {
            var _end = _b.way[_n - 1];
            find_way(_r, _b, _end[0], _end[1]);
            _n = array_length(_b.way);
            if (_n == 0) return true;
            _p = _b.way[0];
        }
        fly_to(_r, _b, _p[0], _p[1], _speed, _turn);
        return _b.at == _n - 1 && point_distance(_b.x, _b.y, _p[0], _p[1]) < 20;
    };

    /// Out by the nearest gap. _t: steps since it began. True once it's gone.
    static fly_out = function(_r, _b, _t, _speed, _turn)
    {
        var _g = gap_near(_b.x);
        if (is_undefined(_r)) fly_to(_r, _b, _g, (abs(_b.x - _g) < 26) ? roof - 90 : max(roof + 60, min(_b.y, roof + 110)), _speed, _turn);
        else if (_b.y < roof + 40 && abs(_b.x - _g) < 30) fly_to(_r, _b, _g, roof - 90, _speed, _turn);
        else
        {
            if (_t mod 60 == 0) find_way(_r, _b, _g, roof + 10);
            fly_way(_r, _b, _speed, _turn);
        }
        return _b.y < roof - 50;
    };

    /// True if (_x, _y) is a place for bee _b to fly to: not where the snakes start; and with a house, inside it
    /// for its guard, and well outside for the others.
    static bee_place = function(_b, _x, _y)
    {
        if (!is_undefined(house))
        {
            var _off = abs(_x - view_w / 2);
            if (_b.guard) return _off < house.half && _y > house.top && _y < house.floor;
            if (_off < house.half + 50 && _y > house.hive - 40 && _y < house.floor + 40) return false;
        }
        return _y > roof + ((array_length(roofs) > 0) ? 60 : 30) && min(point_distance(_x, _y, snakes[0].home_x, snakes[0].home_y), point_distance(_x, _y, snakes[1].home_x, snakes[1].home_y)) > 200;
    };

    /// One bee is always in the house: when it has none, the nearest one flies back in.
    static pick_guard = function()
    {
        var _best = undefined, _best_d = 100000;
        for (var _i = 0; _i < array_length(bees); _i++)
        {
            var _b = bees[_i], _d = point_distance(_b.x, _b.y, view_w / 2, house.floor - 80);
            if (_b.guard) return;
            if (_d < _best_d) { _best_d = _d; _best = _b; }
        }
        if (is_undefined(_best)) return;
        _best.guard = true;
        _best.t = 0;
    };

    /// The bees come in by the gaps, wander from one place to another, and leave after a while. With a house
    /// they come out of its hive, and stay until they're knocked out.
    static step_bees = function()
    {
        if (--bee_t <= 0 && array_length(bees) < level.bees)
        {
            if (is_undefined(house))
            {
                var _g = any_gap();
                array_push(bees, { x: _g, y: roof - 30, vx: 0, vy: BEE_SPEED, way: [[_g, roof + 70]], at: 0, t: 150, stay: BEE_STAY + irandom(BEE_STAY), leaving: false, face: 1, guard: false, grow: 1 });
            }
            else
            {
                var _y = house.hive + 58;
                array_push(bees, { x: view_w / 2, y: _y, vx: 0, vy: 0, way: [[view_w / 2 + choose(-40, 40), _y + 26]], at: 0, t: 60, stay: 0, leaving: false, face: 1, guard: false, grow: 0 });
                puff(view_w / 2, _y, 8, make_colour_rgb(255, 230, 90), 1.8);
            }
            bee_t = BEE_EVERY + irandom(BEE_EVERY);
            sound("buzz");
        }
        if (!is_undefined(house)) pick_guard();
        for (var _i = array_length(bees) - 1; _i >= 0; _i--)
        {
            var _b = bees[_i];
            _b.grow = min(1, _b.grow + 0.05);
            if (--_b.stay == 0) { _b.leaving = true; _b.t = -1; }
            if (_b.leaving) { if (fly_out(bee_room, _b, ++_b.t, BEE_SPEED, 0.07)) { array_delete(bees, _i, 1); continue; } }
            // (The new guard hurries home.)
            else if (fly_way(bee_room, _b, (_b.guard && !bee_place(_b, _b.x, _b.y)) ? BEE_SPEED * 1.7 : BEE_SPEED, 0.07) || --_b.t <= 0)
            {
                // Somewhere else.
                var _x, _y;
                do
                {
                    var _k = bee_room.cells[irandom(array_length(bee_room.cells) - 1)];
                    _x = cell_x(bee_room, _k);
                    _y = cell_y(bee_room, _k);
                }
                until (bee_place(_b, _x, _y));
                find_way(bee_room, _b, _x, _y);
                _b.t = 120 + irandom(240);
            }
            var _bob = sin(t * 0.14 + _i * 2) * 0.7;
            if (fits(bee_room, _b.x, _b.y + _bob)) _b.y += _bob;
            bee_meets(_b);
        }
    };

    /// Bee _b stings the snakes it touches.
    static bee_meets = function(_b)
    {
        for (var _k = 0; _k < 2; _k++) if (here(snakes[_k]) && can_sting(snakes[_k]) && abs(_b.x - snakes[_k].x) < 21 && abs(_b.y - snakes[_k].y) < 22) sting(snakes[_k]);
    };

    /// The Queen Bee: she comes, hunts the snakes, and leaves once she has stung one (or gives up).
    static step_queen = function()
    {
        var _q = queen;
        _q.t++;
        if (_q.state == "away")
        {
            if (_q.visits >= QUEEN_VISITS || (_q.visits > 0 && _q.t < QUEEN_APART)) return;
            // (How far the word is, not the time, brings her: so she fits in a short contest and a long one.)
            var _part = max(string_length(snakes[0].got), string_length(snakes[1].got)) / array_length(word_hidden_letters(word, ""));
            if (_part < (_q.visits + 1) / (QUEEN_VISITS + 1) - 0.01 && _q.t < ((_q.visits == 0) ? QUEEN_FIRST : QUEEN_NEXT)) return;
            _q.state = "coming";
            _q.t = 0;
            _q.gap = any_gap();
            _q.x = _q.gap;
            _q.y = roof - 60;
            _q.vx = 0;
            _q.vy = 0;
            _q.rest = QUEEN_REST;
            _q.stay = QUEEN_STAY;
            sound("growl");
            sound("buzz");
            return;
        }
        if (_q.state == "coming")
        {
            if (_q.t < QUEEN_WARN) return;
            fly_to(undefined, _q, _q.gap, roof + 100, 4, 0.2);
            if (_q.y > roof + 66) { _q.state = "hunt"; _q.t = 0; sound("buzz"); }
            return;
        }
        if (_q.state == "leave")
        {
            if (fly_out(undefined, _q, _q.t, 4.4, 0.1)) { _q.state = "away"; _q.t = 0; _q.visits++; }
            return;
        }

        _q.stay--;
        if (_q.rest > 0) _q.rest--;
        if (_q.t mod 90 == 0) sound("buzz");
        if (_q.state == "hunt")
        {
            // After the nearest snake, but rather the one with more letters; not one that can't be stung now.
            var _best = 100000;
            if (_q.t mod 40 == 1 || !can_sting(snakes[_q.target])) for (var _k = 0; _k < 2; _k++)
            {
                var _far = point_distance(_q.x, _q.y, snakes[_k].x, snakes[_k].y) - string_length(snakes[_k].got) * 50 + (can_sting(snakes[_k]) ? 0 : 5000);
                if (_far < _best) { _best = _far; _q.target = _k; }
            }
            var _p = snakes[_q.target], _d = point_distance(_q.x, _q.y, _p.x, _p.y);
            // She flies to where it's going, not to where it is, straight through what is in between.
            var _ahead = min(26, _d / QUEEN_SPEED * 0.4);
            fly_to(undefined, _q, clamp(_p.x + _p.vx * _ahead, wall_l + 24, wall_r - 24), min(_p.y - 6 + _p.vy * 4, floor_y - 24), can_sting(_p) ? QUEEN_SPEED : 1, 0.07);
            _q.face = (_p.x >= _q.x) ? 1 : -1;
            if (_q.stay <= 0) { _q.state = "leave"; _q.t = 0; return; }
            if (_d < QUEEN_REACH && _q.rest == 0 && can_sting(_p)) { _q.state = "aim"; _q.t = 0; sound("charge"); }
        }
        else if (_q.state == "aim")
        {
            // She rears back for a moment, then darts to where the snake will be.
            var _p = snakes[_q.target];
            _q.ang = point_direction(_q.x, _q.y, _p.x + _p.vx * 8, clamp(_p.y + _p.vy * 5, roof + 40, floor_y - 12));
            _q.face = (_p.x >= _q.x) ? 1 : -1;
            slide(undefined, _q, -lengthdir_x(1.2, _q.ang), -lengthdir_y(1.2, _q.ang));
            if (_q.t >= QUEEN_AIM) { _q.state = "dash"; _q.t = 0; sound("whip"); }
        }
        else if (_q.state == "dash")
        {
            slide(undefined, _q, lengthdir_x(QUEEN_DASH_SPEED, _q.ang), lengthdir_y(QUEEN_DASH_SPEED, _q.ang));
            _q.face = (lengthdir_x(1, _q.ang) >= 0) ? 1 : -1;
            puff(_q.x, _q.y, 1, make_colour_rgb(255, 230, 90), 1);
            if (_q.t >= QUEEN_DASH) { _q.state = "hunt"; _q.t = 0; _q.rest = QUEEN_REST; _q.vx = lengthdir_x(3, _q.ang); _q.vy = lengthdir_y(3, _q.ang); }
        }
        _q.x = clamp(_q.x, wall_l + 24, wall_r - 24);
        _q.y = clamp(_q.y, roof + 40, floor_y - 20);
        queen_meets();
    };

    /// The Queen stings the snake she touches, and leaves.
    static queen_meets = function()
    {
        for (var _k = 0; _k < 2; _k++)
        {
            var _p = snakes[_k];
            if (!here(_p) || !can_sting(_p) || abs(queen.x - _p.x) >= 30 || abs(queen.y - _p.y) >= 30) continue;
            sting(_p);
            queen_leaves();
            return;
        }
    };

    static queen_leaves = function() { queen.state = "leave"; queen.t = 0; };

    /// A bee touched snake _p (or the worm, or it fell in the river): back to where it started, without what's on
    /// its tongue.
    static sting = function(_p, _text = "OUCH!", _sound = "hurt")
    {
        _p.dipped = false;
        _p.out_t = STING_FLY;
        _p.out_x = _p.x;
        _p.out_y = _p.y;
        _p.tongue_t = 0;
        _p.tongue_len = 0;
        _p.buffer = 0;
        _p.vx = 0;
        _p.vy = 0;
        let_go(_p);
        sound(_sound);
        puff(_p.x, _p.y, 16, make_colour_rgb(255, 230, 90), 3);
        tell(_p, _text, make_colour_rgb(255, 150, 120), 80);
    };

    /// What's on snake _p's tongue goes back to where it was.
    static let_go = function(_p)
    {
        for (var _i = 0; _i < array_length(letters); _i++) if (letters[_i].by_pid == _p.pid) { letters[_i].by_pid = -1; letters[_i].x = letters[_i].hx; letters[_i].pull = 0; }
        if (!is_undefined(shroom) && shroom.by_pid == _p.pid) { shroom.by_pid = -1; shroom.x = shroom.hx; shroom.y = shroom.hy; shroom.pull = 0; }
    };

    static shroom_colour = function(_kind) { return (_kind == "pepper") ? make_colour_rgb(255, 130, 50) : make_colour_rgb(190, 150, 255); };

    /// The mushroom (of kind _kind) is gone: how long until the next one, and which kind that is.
    static end_shroom = function(_kind)
    {
        shroom_t = (level.shroom == "both") ? SHROOM_BOTH : SHROOM_EVERY;
        if (level.shroom == "both") shroom_next = (_kind == "pepper") ? "magic" : "pepper";
        shroom = undefined;
    };

    static step_shroom = function()
    {
        if (is_undefined(shroom))
        {
            if (--shroom_t > 0) return;
            // Somewhere about as far from one snake as from the other.
            var _best = undefined, _score_best = 100000;
            repeat (10)
            {
                var _s = shroom_spots[irandom(array_length(shroom_spots) - 1)];
                var _da = point_distance(_s[0], _s[1], snakes[0].x, snakes[0].y), _db = point_distance(_s[0], _s[1], snakes[1].x, snakes[1].y);
                var _off = abs(_da - _db) + random(140) + ((min(_da, _db) < 120) ? 2000 : 0);
                for (var _i = 0; _i < array_length(treats); _i++) if (point_distance(_s[0], _s[1], treats[_i].x, treats[_i].y) < 50) _off += 2000;
                if (_off < _score_best) { _score_best = _off; _best = _s; }
            }
            shroom = { x: _best[0], y: _best[1], hx: _best[0], hy: _best[1], kind: shroom_next, age: 0, by_pid: -1, pull: 0 };
            sound("spring");
            puff(shroom.x, shroom.y - 10, 14, shroom_colour(shroom.kind), 2.4);
            return;
        }
        shroom.age++;
        if (shroom.by_pid < 0)
        {
            if (shroom.age mod 14 == 0) puff(shroom.x + random_range(-12, 12), shroom.y - 14, 1, (shroom.kind == "pepper") ? shroom_colour("pepper") : make_colour_hsv(irandom(255), 120, 255), 1);
            if (shroom.age > SHROOM_LIFE) { puff(shroom.x, shroom.y - 10, 8, shroom_colour(shroom.kind), 1.8); end_shroom(shroom.kind); }
            return;
        }
        // On a tongue: into the mouth.
        var _p = snakes[shroom.by_pid], _mx = mouth_x(_p), _my = _p.y + 18;
        shroom.x = lerp(shroom.x, _mx, 0.3);
        shroom.y = lerp(shroom.y, _my, 0.3);
        if (++shroom.pull > 14 || point_distance(shroom.x, shroom.y, _mx, _my) < 10) eat_shroom(_p, shroom.kind);
    };

    static eat_shroom = function(_p, _kind)
    {
        end_shroom(_kind);
        sound("oneup");
        puff(mouth_x(_p), _p.y + 6, 18, shroom_colour(_kind), 3);
        if (_kind == "pepper") { _p.long_t = PEPPER_LONG; tell(_p, "GIANT TONGUE!", make_colour_rgb(255, 170, 90), 80); }
        else { _p.fast_t = SHROOM_FAST; tell(_p, "SUPER SPEED!", make_colour_rgb(200, 180, 255), 80); }
    };

    // ---------- The snakes ----------

    static mouth_x = function(_p) { return _p.x + _p.facing * 17; };

    static tell = function(_p, _text, _col = c_white, _time = 60) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    static step = function()
    {
        t++;
        if (notice_t > 0) step_notice();
        else if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            if (t == 180)
            {
                phase = "go";
                t = 0;
                sound("flag");
                for (var _i = 0; _i < 2; _i++) tell(snakes[_i], "GO!", make_colour_rgb(160, 255, 140), 50);
            }
        }
        // (They take turns to go first, so neither gets every letter that both reach at once.)
        for (var _i = 0; _i < 2; _i++) move(snakes[(_i + t) mod 2]);
        if (phase == "go" && winner < 0) 
        {
            step_letters();
            if (level.mango) { step_mango(); step_honeys(); }
            if (level.bees > 0) step_bees();
            if (level.queen) step_queen();
            if (level.treats) step_ghosts();
            if (river > 0) step_worm();
            if (level.shroom != "") step_shroom();
        }
        for (var _i = array_length(flying) - 1; _i >= 0; _i--)
        {
            var _f = flying[_i];
            if (++_f.age < WORD_FLY) continue;
            snakes[_f.pid].shown[_f.slot] = 1;
            puff(slot_x(_f.pid) * zoom, slot_y(_f.slot) * zoom, 8, make_colour_rgb(255, 230, 120), 2);
            sound("gem");
            array_delete(flying, _i, 1);
        }
        for (var _i = 0; _i < 2; _i++) for (var _k = 0; _k < string_length(word); _k++) if (snakes[_i].shown[_k] > 0) snakes[_i].shown[_k]++;
        move_bits();
        if (winner < 0) return;
        if (++end_t mod 14 == 1 && end_t < 100) puff(random_range(wall_l + 40, wall_r - 40), random_range(80, 260) * zoom, 16, make_colour_hsv(irandom(255), 170, 255), 4);
        if (end_t >= 150) phase = "over";
    };

    static is_last = function() { return level_at == array_length(xmas_word_levels()) - 1; };

    /// After the last level: the page with the Wordsolver Champion.
    static crown = function()
    {
        crown_t = 1;
        bits = [];
        sound("charge");
    };

    /// Where the champion's page leads to.
    static after_crown = function() { return "THE HISS-MAS GAMES"; };

    static step_champion = function()
    {
        crown_t++;
        move_bits();
        if (crown_t < CROWN_ROLL) { if (crown_t mod 9 == 0) sound("rattle"); return; }
        var _t = crown_t - CROWN_ROLL;
        if (_t == 0) { sound("boss_win"); for (var _k = 0; _k < 5; _k++) puff(200 + _k * 60, 190, 16, make_colour_hsv(_k * 50, 170, 255), 6); }
        if (_t == 70) xmas_sfx("hoho");
        // Fireworks, fewer after a while.
        if (_t mod ((_t < 400) ? 32 : 80) == 20)
        {
            puff(random_range(60, 580), random_range(50, 150), 22, make_colour_hsv(irandom(255), 170, 255), 5);
            if (_t < 400) sound("pop");
        }
    };

    /// The top of the platform that feet at _x (half as wide as _hw) come down on, from _from to _to;
    /// undefined if there's none.
    static landing = function(_x, _hw, _from, _to)
    {
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            var _l = ledges[_i];
            if (_x + _hw > _l.x1 && _x - _hw < _l.x2 && _from <= _l.y + 0.5 && _to >= _l.y) return _l.y;
        }
        return undefined;
    };

    /// The solid block that a snake at (_x, _y) would be in; undefined if none.
    static solid_at = function(_x, _y)
    {
        for (var _i = 0; _i < array_length(solids); _i++)
        {
            var _s = solids[_i];
            if (_x + 9 > _s.x1 && _x - 9 < _s.x2 && _y + 12 > _s.y1 + 1 && _y - 12 < _s.y2) return _s;
        }
        return undefined;
    };

    /// One step of snake _p.
    static move = function(_p)
    {
        var _in = controls(_p);
        var _playing = phase == "go" && winner < 0;
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;

        // Stung: it flies back to where it started.
        if (_p.out_t > 0)
        {
            _p.out_t--;
            var _q = 1 - _p.out_t / STING_FLY;
            _q = _q * _q * (3 - 2 * _q);
            _p.x = lerp(_p.out_x, _p.home_x, _q);
            _p.y = lerp(_p.out_y, _p.home_y, _q) - dsin(180 * _q) * 40;
            if (_p.out_t mod 3 == 0) puff(_p.x, _p.y, 2, make_colour_rgb(255, 230, 90), 1.2);
            if (_p.out_t == 0) { _p.safe_t = STING_SAFE; _p.ground = true; _p.facing = (_p.pid == 0) ? 1 : -1; sound("bonk"); }
            body(_p);
            return;
        }
        if (_p.safe_t > 0) _p.safe_t--;
        if (_p.safe_t == 0) _p.dipped = false;
        if (_p.swap_cd > 0) _p.swap_cd--;
        if (_p.swap_t > 0 && --_p.swap_t == 0) { _p.swap_cd = GHOST_SAFE; sound("snap"); }
        if (_p.fast_t > 0)
        {
            _p.fast_t--;
            if (_p.fast_t mod 3 == 0 && abs(_p.vx) > 1) puff(_p.x - _p.facing * 14, _p.y + 6, 1, make_colour_hsv((t * 6) mod 256, 150, 255), 1);
            if (_p.fast_t == 0) sound("snap");
        }
        if (_p.long_t > 0)
        {
            _p.long_t--;
            if (_p.long_t mod 9 == 0) puff(mouth_x(_p), _p.y + 5, 1, make_colour_rgb(255, 130 + irandom(80), 40), 1);
            if (_p.long_t == 0) sound("snap");
        }

        // Stuck in snow-honey: it can only wriggle.
        if (_p.honey_cd > 0) _p.honey_cd--;
        if (_p.honey_t > 0 && _playing)
        {
            _p.honey_t -= (_in.jump_pressed || _in.tongue) ? HONEY_WRIGGLE : 1;
            if (_p.honey_t <= 0) { _p.honey_t = 0; _p.honey_cd = HONEY_SAFE; sound("pop"); puff(_p.x, _p.y - 4, 10, c_white, 2.4); }
            _playing = false;
            if (_p.ground) _p.vx = 0;
        }

        // Running.
        var _dir = _playing ? _in.right - _in.left : 0;
        if (_p.swap_t > 0) _dir = -_dir;
        if (_dir != 0)
        {
            var _max = (_p.fast_t > 0) ? 5.4 : 3.3;
            _p.vx = clamp(_p.vx + _dir * ((_p.fast_t > 0) ? 0.6 : 0.35) * (_p.ground ? 1 : 0.7), -_max, _max);
            if (_p.tongue_t == 0) _p.facing = _dir;
        }
        else if (_p.ground) _p.vx = approach(_p.vx, 0, 0.4);

        // Jumping, and dropping through a platform.
        var _drop = false;
        if (_p.ground) _p.coyote = 6; else if (_p.coyote > 0) _p.coyote--;
        if (_playing && _in.jump_pressed) _p.buffer = 6; else if (_p.buffer > 0) _p.buffer--;
        if (_p.buffer > 0 && _p.coyote > 0)
        {
            if (_in.down && _p.ground)
            {
                if (_p.y + 12 < floor_y - 1 && is_undefined(solid_at(_p.x, _p.y + 4))) { _drop = true; _p.y += 2; }
            }
            else
            {
                _p.vy = -11.4;
                sound("jump");
                puff(_p.x, _p.y + 12, 4, c_white, 1.4);
            }
            _p.buffer = 0;
            _p.coyote = 0;
        }
        if (_playing && !_in.jump_held && _p.vy < -3) _p.vy *= 0.6;
        // (The winner hops for joy.)
        if (winner == _p.pid && _p.ground) _p.vy = -6;

        // Moving.
        _p.vy = min(_p.vy + 0.45, 9);
        _p.x += _p.vx;
        if (_p.x < wall_l + 10 || _p.x > wall_r - 10) { _p.x = clamp(_p.x, wall_l + 10, wall_r - 10); _p.vx = 0; }
        var _wall = solid_at(_p.x, _p.y);
        if (!is_undefined(_wall))
        {
            _p.x = (_p.x - _p.vx < (_wall.x1 + _wall.x2) / 2) ? _wall.x1 - 9 : _wall.x2 + 9;
            _p.vx = 0;
        }
        var _feet = _p.y + 12, _was_air = !_p.ground, _fall = _p.vy;
        _p.y += _p.vy;
        // (Its head against the bottom of a block.)
        _wall = (_p.vy < 0) ? solid_at(_p.x, _p.y) : undefined;
        if (!is_undefined(_wall)) { _p.y = _wall.y2 + 12; _p.vy = 0; }
        _p.ground = false;
        if (_p.vy >= 0 && !_drop)
        {
            var _top = landing(_p.x, 9, _feet, _p.y + 12);
            if (!is_undefined(_top))
            {
                _p.y = _top - 12;
                _p.vy = 0;
                _p.ground = true;
                if (_was_air && _fall > 4) puff(_p.x, _top, 5, c_white, 1.6);
            }
        }
        else if (_p.y - 14 < ceil_y) { _p.y = ceil_y + 14; _p.vy = max(_p.vy, 0); }

        // In the chocolate: between its banks, and then under.
        if (river > 0 && _p.y + 12 > floor_y + 1)
        {
            _p.x = clamp(_p.x, view_w / 2 - river + 10, view_w / 2 + river - 10);
            if (_p.y > floor_y + 12)
            {
                puff(_p.x, floor_y + 4, 24, make_colour_rgb(130, 72, 42), 3.6);
                if (winner >= 0) { _p.y = floor_y + 10; _p.vy = -11; }
                else { sting(_p, "CHOCO-DIPPED!", "splash"); _p.dipped = true; body(_p); return; }
            }
        }

        // The tongue: out, a moment there, and back.
        if (_playing && _in.tongue && _p.tongue_t == 0) { _p.tongue_t = 1; _p.tongue_max = (_p.long_t > 0) ? PEPPER_REACH : WORD_TONGUE; sound("tongue"); }
        if (_p.tongue_t > 0)
        {
            var _k = ++_p.tongue_t;
            _p.tongue_len = _p.tongue_max * ((_k <= 7) ? _k / 7 : ((_k <= 11) ? 1 : max(0, 1 - (_k - 11) / 8)));
            _p.tongue_len = min(_p.tongue_len, max(0, (_p.facing > 0) ? wall_r - mouth_x(_p) : mouth_x(_p) - wall_l));
            // (It stops at a block too.)
            for (var _i = 0; _i < array_length(solids); _i++)
            {
                var _s = solids[_i], _mx = mouth_x(_p), _my = _p.y + 6;
                if (_my <= _s.y1 || _my >= _s.y2) continue;
                if (_p.facing > 0 && _s.x2 > _mx) _p.tongue_len = min(_p.tongue_len, max(0, _s.x1 - _mx));
                if (_p.facing < 0 && _s.x1 < _mx) _p.tongue_len = min(_p.tongue_len, max(0, _mx - _s.x2));
            }
            if (_k > 19) { _p.tongue_t = 0; _p.tongue_len = 0; }
        }
        if (_playing) touch(_p);
        body(_p);
    };

    /// How big the letters are drawn: bigger when the level is zoomed out.
    static letter_size = function() { return (zoom > 1) ? 1.2 : 1; };

    /// How thick snake _p's tongue is (1, or more with the pepper-mushroom).
    static tongue_size = function(_p) { return (_p.tongue_max > WORD_TONGUE) ? PEPPER_THICK : 1; };

    /// True if snake _p's tongue touches something at (_x, _y) that is _r in radius. All of the tongue that
    /// can be seen counts, its forked tip too, and on its way out as well as back.
    static on_tongue = function(_p, _x, _y, _r)
    {
        if (_p.tongue_t == 0) return false;
        var _mx = mouth_x(_p), _my = _p.y + 6, _k = tongue_size(_p);
        return point_segment_distance(_x, _y, _mx, _my, _mx + _p.facing * (_p.tongue_len + WORD_FORK * _k), _my) < _r + (_k - 1) * 2.5;
    };

    /// The letters that snake _p reaches: with its body they're its at once, with its tongue they come.
    static touch = function(_p)
    {
        // Bees and the mushroom: only with the tongue.
        if (_p.tongue_t > 0)
        {
            for (var _i = array_length(bees) - 1; _i >= 0; _i--)
            {
                var _b = bees[_i];
                if (!on_tongue(_p, _b.x, _b.y, 17)) continue;
                array_delete(bees, _i, 1);
                bee_t = max(bee_t, BEE_AFTER);
                sound("pop");
                puff(_b.x, _b.y, 16, make_colour_rgb(255, 230, 90), 3);
            }
            for (var _i = array_length(ghosts) - 1; _i >= 0; _i--)
            {
                var _g = ghosts[_i];
                if (_g.t < 20 || !on_tongue(_p, _g.x, _g.y, 18)) continue;
                array_delete(ghosts, _i, 1);
                sound("pop");
                puff(_g.x, _g.y, 16, c_white, 3);
                tell(_p, "YUM!", c_white, 45);
            }
            for (var _i = 0; _i < array_length(treats); _i++) if (!treats[_i].open && treats[_i].t >= WORD_POP && on_tongue(_p, treats[_i].x, treats[_i].y - 18, 20)) open_treat(treats[_i], _p);
            // (The Queen doesn't mind.)
            if (queen.state != "away" && _p.note_t == 0 && on_tongue(_p, queen.x, queen.y, 28))
            {
                sound("clank");
                puff(queen.x, queen.y, 6, c_white, 2);
                tell(_p, "SHE'S TOO TOUGH!", make_colour_rgb(255, 170, 120), 50);
            }
            if (!is_undefined(shroom) && shroom.by_pid < 0 && on_tongue(_p, shroom.x, shroom.y - 12, 16)) { shroom.by_pid = _p.pid; sound("slurp"); }
        }
        if (!is_undefined(shroom) && shroom.by_pid < 0 && _p.note_t == 0 && abs(shroom.x - _p.x) < 14 && abs(shroom.y - 12 - _p.y) < 14) tell(_p, "USE YOUR TONGUE!", make_colour_rgb(200, 180, 255), 70);
        for (var _i = 0; _i < array_length(treats); _i++) if (!treats[_i].open && _p.note_t == 0 && abs(treats[_i].x - _p.x) < 14 && abs(treats[_i].y - 14 - _p.y) < 14) tell(_p, "USE YOUR TONGUE!", make_colour_rgb(255, 200, 110), 70);
        for (var _i = array_length(letters) - 1; _i >= 0; _i--)
        {
            var _l = letters[_i];
            if (_l.age < WORD_POP || _l.by_pid >= 0) continue;
            if (abs(_l.x - _p.x) < PICKUP_X && abs(_l.y - _p.y) < PICKUP_Y) { array_delete(letters, _i, 1); take(_p, _l); }
            else if (on_tongue(_p, _l.x, _l.y, 16 * letter_size() + 2))
            {
                _l.by_pid = _p.pid;
                sound("slurp");
            }
            if (winner >= 0) return;
        }
    };

    /// The body follows like a rope, and lies on the platforms (as update_body in obj_player).
    static body = function(_p)
    {
        var _px = _p.x - _p.facing * 9, _py = _p.y + 5;
        for (var _i = 0; _i < _p.len; _i++)
        {
            var _s = _p.segs[_i], _r = (_i == _p.len - 1) ? 5 : 8;
            _s[@ 1] += 2.2;
            var _top = landing(_s[0], 0, _s[1] + _r - 7, _s[1] + _r);
            if (!is_undefined(_top)) _s[@ 1] = _top - _r;
            var _d = point_distance(_px, _py, _s[0], _s[1]);
            if (_d > 11)
            {
                _s[@ 0] = _px + (_s[0] - _px) / _d * 11;
                _s[@ 1] = _py + (_s[1] - _py) / _d * 11;
            }
            _s[@ 0] = clamp(_s[0], wall_l + 6, wall_r - 6);
            _px = _s[0];
            _py = _s[1];
        }
    };

    // ---------- Drawing ----------

    /// Where the places of player _pid's word are, down its wall.
    static slot_x = function(_pid) { return (_pid == 0) ? WORD_LEFT / 2 : (WORD_RIGHT + WORD_W) / 2; };
    static slot_y = function(_slot) { return 122 + _slot * min(58, 270 / max(1, string_length(word) - 1)); };

    /// How big words over the level are drawn, so they can still be read when it's zoomed out.
    static text_size = function(_size) { return _size * lerp(1, zoom, 0.7); };

    static draw = function()
    {
        if (crown_t > 0) { draw_champion(); return; }
        // The walls and the strip are drawn on the screen (_frame), all else in the level, zoomed out (_world).
        var _m = matrix_get(matrix_world), _s = 640 / WORD_W;
        var _frame = matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _s, _s, 1), _m);
        _s /= zoom;
        var _world = matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _s, _s, 1), _m);
        matrix_set(matrix_world, _world);
        if (level.back == "spring") draw_garden();
        else if (level.back == "hive") draw_hive();
        else if (level.back == "candy") draw_candy();
        else if (level.back == "nightmare") draw_nightmare();
        else draw_back();
        if (level.mango) draw_climb();
        if (!is_undefined(house)) draw_house();
        for (var _i = 0; _i < array_length(solids); _i++) draw_solid(solids[_i]);
        for (var _i = 0; _i < array_length(ledges); _i++) draw_ledge(ledges[_i]);
        for (var _i = 0; _i < array_length(roofs); _i++)
        {
            var _r = roofs[_i];
            draw_ledge(_r);
            xmas_lights(_r.x1, roof + 30, _r.x2, roof + 30, 12, round((_r.x2 - _r.x1) / 30), 4);
        }
        if (!is_undefined(house)) draw_beehive();
        if (river > 0) draw_river();
        if (queen.state == "coming") draw_gap_glow();
        matrix_set(matrix_world, _frame);
        for (var _i = 0; _i < 2; _i++) draw_wall(_i);
        matrix_set(matrix_world, _world);
        if (level.mango) draw_mango();
        for (var _i = 0; _i < array_length(flowers); _i++) draw_flower(flowers[_i]);
        for (var _i = 0; _i < array_length(letters); _i++) draw_letter(letters[_i]);
        for (var _i = 0; _i < array_length(treats); _i++) draw_treat(treats[_i]);
        draw_shroom();
        for (var _i = 0; _i < array_length(bees); _i++)
        {
            var _b = bees[_i];
            draw_sprite_ext(spr_xmas_bee, (t div 3) mod 2, _b.x, _b.y, _b.face * _b.grow, _b.grow, -_b.vy * _b.face * 5, c_white, 1);
        }
        for (var _i = 0; _i < 2; _i++) draw_snake(snakes[_i]);
        for (var _i = 0; _i < array_length(ghosts); _i++) draw_ghost(ghosts[_i]);
        if (queen.state != "away") draw_queen();
        for (var _i = 0; _i < array_length(honeys); _i++) draw_sprite_ext(spr_xmas_honey, 0, honeys[_i].x, honeys[_i].y, 1.1, 1.1, honeys[_i].age * -sign(honeys[_i].vx) * 9, c_white, 1);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        matrix_set(matrix_world, _frame);
        for (var _i = 0; _i < array_length(flying); _i++)
        {
            var _f = flying[_i], _q = _f.age / WORD_FLY;
            _q = _q * _q * (3 - 2 * _q);
            draw_bubble(lerp(_f.x, slot_x(_f.pid), _q), lerp(_f.y, slot_y(_f.slot), _q) - dsin(180 * _q) * 40, _f.ch, 1 + 0.3 * _q, slot_colour(_f.slot));
        }
        draw_strip();
        if (winner < 0 && (queen.state == "coming" || (queen.state == "hunt" && queen.stay > QUEEN_STAY - 40)) && (t div 12) mod 4 != 3) hud_text(WORD_W / 2, 74, (queen.visits == 0) ? "THE QUEEN BEE!" : "THE QUEEN IS BACK!", 0.9, fa_center, make_colour_rgb(255, 210, 70));
        matrix_set(matrix_world, _m);
        if (phase == "over") { draw_over(); return; }
        if (paused) { draw_paused(); return; }
        if (notice_t > 0) { if (level.notice == "vowel") draw_notice(); else draw_tricks(); }
        else if (phase == "ready")
        {
            // (On a dark band, so it can be read over the platforms.)
            draw_set_colour(c_black);
            draw_set_alpha(0.55);
            draw_roundrect_ext(110, 112, 530, 246, 20, 20, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
            draw_ready();
            var _name = "LEVEL " + string(level_at + 1) + ": " + level.name;
            hud_text(320, 122, _name, 0.55 * min(1, 28 / string_length(_name)), fa_center, make_colour_rgb(160, 255, 200));
            body_text(320, 226, level.hint, c_white, fa_center);
        }
        else if (winner >= 0 && end_t > 40) xmas_rainbow_text(320, 110, word + "!", 1.3);
    };

    /// The night behind it all: dark, so the letters stand out.
    static draw_back = function()
    {
        var _c1 = make_colour_rgb(8, 10, 34), _c2 = make_colour_rgb(30, 40, 98);
        draw_rectangle_colour(0, 0, WORD_W, WORD_H, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 40; _i++)
        {
            draw_set_alpha(0.25 + 0.35 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
            draw_circle(wall_l + (_i * 97.3) mod (wall_r - wall_l), roof + (_i * 53.7) mod 230, (_i mod 7 == 0) ? 1.6 : 0.8, false);
        }
        draw_set_alpha(1);
        var _dim = make_colour_rgb(74, 82, 130);
        draw_sprite_ext(spr_xmas_bg_far, 0, -100, 214, 1, 1, 0, _dim, 1);
        draw_sprite_ext(spr_xmas_bg_near, 0, -40, 262, 1, 1, 0, _dim, 1);
        // Snow, falling gently.
        draw_set_colour(c_white);
        draw_set_alpha(0.4);
        for (var _i = 0; _i < 30; _i++) draw_circle(wall_l + (_i * 71.9 + sin(t * 0.01 + _i) * 24 + 700) mod (wall_r - wall_l), roof + (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod 390, 1 + (_i mod 3) * 0.5, false);
        draw_set_alpha(1);
    };

    /// Inside the hive: its cells, light that comes and goes in them, and snow that falls in by the gaps.
    static draw_hive = function()
    {
        draw_set_colour(make_colour_rgb(28, 15, 38));
        draw_rectangle(0, 0, view_w, view_h, false);
        draw_sprite_ext(spr_xmas_hive, 0, wall_l, roof, zoom, (floor_y - roof) / 382, 0, make_colour_rgb(205, 200, 225), 1);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < 6; _i++)
        {
            draw_set_alpha(0.1 + 0.05 * sin(t * 0.02 + _i * 1.9));
            draw_circle_colour(lerp(wall_l, wall_r, (_i * 0.37 + 0.12) mod 1), lerp(roof, floor_y, (_i * 0.29 + 0.2) mod 1), 90 * zoom, make_colour_rgb(255, 150, 50), c_black, false);
        }
        gpu_set_blendmode(bm_normal);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 28; _i++)
        {
            var _g = level.gaps[_i mod array_length(level.gaps)], _q = ((_i * 47.3 + t * (0.5 + (_i mod 4) * 0.15)) mod 260) / 260;
            draw_set_alpha(0.6 * (1 - _q));
            draw_circle(lerp(_g[0], _g[1], (_i * 0.381) mod 1) + sin(t * 0.015 + _i) * 24 * _q, roof + _q * 260, 1.1 + (_i mod 3) * 0.5, false);
        }
        draw_set_alpha(1);
    };

    /// Behind the gingerbread house: a night in a land of sweets, with sugar falling.
    static draw_candy = function()
    {
        var _c1 = make_colour_rgb(14, 16, 52), _c2 = make_colour_rgb(84, 62, 138), _w = wall_r - wall_l;
        draw_rectangle_colour(0, 0, view_w, view_h, _c1, _c1, _c2, _c2, false);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 40; _i++)
        {
            draw_set_alpha(0.2 + 0.35 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_circle(wall_l + (_i * 137.3) mod _w, roof + (_i * 53.7) mod 200, (_i mod 7 == 0) ? 1.8 : 1, false);
        }
        draw_set_alpha(1);
        draw_sprite_ext(spr_xmas_candy, 0, (view_w - 1024) / 2, floor_y - 400, 1, 1, 0, make_colour_rgb(112, 112, 150), 1);
        draw_set_colour(c_white);
        draw_set_alpha(0.45);
        for (var _i = 0; _i < 36; _i++) draw_circle(wall_l + (_i * 71.9 + sin(t * 0.01 + _i) * 28 + _w) mod _w, roof + (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod (floor_y - roof), 1.2 + (_i mod 3) * 0.5, false);
        draw_set_alpha(1);
    };

    /// The gingerbread house from inside, behind its walls.
    static draw_house = function() { draw_sprite(spr_xmas_parlour, 0, view_w / 2 - 208, house.hive - 32); };

    /// The hive in it, which shakes before a bee comes out; and the lights on the house.
    static draw_beehive = function()
    {
        var _x = view_w / 2, _soon = phase == "go" && bee_t < 40 && array_length(bees) < level.bees;
        draw_sprite_ext(spr_xmas_beehive, 0, _x, house.hive - 2, 1, 1, _soon ? sin(t * 0.9) * 5 : sin(t * 0.03) * 1.5, c_white, 1);
        for (var _k = -1; _k <= 1; _k += 2) xmas_lights(_x + _k * house.half, house.top + 4, _x + _k * 100, house.top + 4, 8, 4, 3);
        xmas_lights(_x - house.half - 32, house.floor + 34, _x + house.half + 32, house.floor + 34, 12, 16, 3.5);
    };

    /// Before the start: only the house is lit, with an A in its flower.
    static draw_notice = function()
    {
        var _q = min(1, t / 20, notice_t / 10), _s = 640 / view_w, _m = view_w / 2, _f = flowers[0];
        var _x1 = (_m - house.half - 76) * _s, _x2 = (_m + house.half + 76) * _s, _y1 = (house.hive - 38) * _s, _y2 = (house.floor + 50) * _s;
        draw_set_colour(c_black);
        draw_set_alpha(0.72 * _q);
        draw_rectangle(0, 0, 640, _y1, false);
        draw_rectangle(0, _y2, 640, 360, false);
        draw_rectangle(0, _y1, _x1, _y2, false);
        draw_rectangle(_x2, _y1, 640, _y2, false);
        var _size = (1.5 + 0.08 * sin(t * 0.12)) * _q, _x = _f.x * _s, _y = _f.foot * _s - 26 * _size, _hop = abs(sin(t * 0.1)) * 6;
        gpu_set_blendmode(bm_add);
        draw_set_alpha((0.3 + 0.12 * sin(t * 0.12)) * _q);
        draw_circle_colour(_x, _y, 62, make_colour_rgb(255, 210, 110), c_black, false);
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        draw_sprite_ext(spr_xmas_bloom, 3, _x, _f.foot * _s, _size, _size, 0, flower_colour(_f), 1);
        draw_bubble(_x, _y, "A", _size * 0.8);
        // (Two arrows, from the doors to the flower.)
        draw_set_colour(make_colour_rgb(255, 230, 120));
        draw_set_alpha(_q);
        for (var _k = -1; _k <= 1; _k += 2)
        {
            var _ax = _x + _k * (62 + _hop);
            draw_triangle(_ax, _y, _ax + _k * 14, _y - 10, _ax + _k * 14, _y + 10, false);
            draw_line_width(_ax + _k * 13, _y, _ax + _k * 28, _y, 7);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        hud_text(320, 44, "LOOKING FOR A VOWEL?", 0.9, fa_center, make_colour_rgb(255, 230, 120), _q);
        body_text(320, 292, "A, E, I, O and U only bloom inside the gingerbread house!", c_white, fa_center);
        if (t >= 90) body_text(320, 316, "Jump: go on", make_colour_rgb(170, 180, 220), fa_center);
    };

    /// Behind the crooked tree: the moon with bats before it, crooked houses and gravestones; the tree; and snow.
    static draw_nightmare = function()
    {
        var _w = wall_r - wall_l, _x = view_w / 2;
        draw_sprite_ext(spr_xmas_nightmare, 0, _x - 512, floor_y - 590, 1, 1, 0, make_colour_rgb(166, 158, 186), 1);
        draw_set_colour(make_colour_rgb(20, 10, 34));
        for (var _i = 0; _i < 6; _i++)
        {
            var _bx = wall_l + (_i * 211.3 + t * (0.5 + _i * 0.09)) mod _w, _by = 120 + (_i * 67) mod 190 + sin(t * 0.03 + _i * 2) * 22, _s = 0.7 + (_i mod 3) * 0.25, _f = sin(t * 0.3 + _i) * 7 * _s;
            draw_triangle(_bx - 17 * _s, _by - _f, _bx, _by - 3 * _s, _bx - 5 * _s, _by + 5 * _s, false);
            draw_triangle(_bx + 17 * _s, _by - _f, _bx, _by - 3 * _s, _bx + 5 * _s, _by + 5 * _s, false);
            draw_circle(_bx, _by, 4 * _s, false);
        }
        draw_set_colour(c_white);
        draw_sprite(spr_xmas_crooktree, 0, _x - 280, view_h - 600);
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            var _l = ledges[_i];
            if (_l.look == 2 && _l.y < 500) xmas_lights(_l.x1 + 4, _l.y + 30, _l.x2 + 4, _l.y + 30, 9, round((_l.x2 - _l.x1) / 22), 3.4);
        }
        draw_set_colour(c_white);
        draw_set_alpha(0.5);
        for (var _i = 0; _i < 44; _i++) draw_circle(wall_l + (_i * 71.9 + sin(t * 0.012 + _i) * 34 + _w) mod _w, roof + (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod (floor_y - roof), 1.4 + (_i mod 3) * 0.6, false);
        draw_set_alpha(1);
    };

    /// The chocolate river, and the worm that comes up out of it.
    static draw_river = function()
    {
        var _x1 = view_w / 2 - river, _x2 = view_w / 2 + river, _y = floor_y + 6, _c1 = make_colour_rgb(150, 86, 50), _c2 = make_colour_rgb(62, 28, 16);
        draw_set_colour(make_colour_rgb(34, 15, 10));
        draw_rectangle(_x1, floor_y, _x2, view_h, false);
        draw_set_colour(c_white);
        if (worm.up > 0) draw_sprite_ext(spr_xmas_chocworm, (worm.state == "stay" && (worm.t div 9) mod 2 == 0) ? 0 : 1, worm_x(), worm_top(), 1, 1, (worm.state == "stay") ? sin(worm.t * 0.25) * 1.5 : 0, c_white, 1);
        draw_primitive_begin(pr_trianglestrip);
        for (var _x = _x1; _x <= _x2; _x += 8)
        {
            draw_vertex_colour(_x, _y + sin(_x * 0.07 + t * 0.06) * 2.4 + sin(_x * 0.031 - t * 0.04) * 1.6, _c1, 1);
            draw_vertex_colour(_x, view_h, _c2, 1);
        }
        draw_primitive_end();
        draw_set_colour(make_colour_rgb(196, 130, 84));
        for (var _i = 0; _i < 7; _i++)
        {
            var _hx = _x1 + 16 + (_i * 53 + t * 0.3) mod (river * 2 - 56);
            draw_line_width(_hx, _y + 7 + (_i mod 3) * 5, _hx + 16 + (_i mod 2) * 8, _y + 7 + (_i mod 3) * 5, 2);
        }
        if (worm.state == "warn") for (var _i = 0; _i < 5; _i++)
        {
            var _q = ((worm.t + _i * 9) mod 22) / 22;
            draw_set_colour(_c1);
            draw_circle(worm_x() - 26 + _i * 13, _y + 3 - _q * 9, 3 + 6 * _q, false);
            draw_set_colour(make_colour_rgb(224, 164, 116));
            draw_circle(worm_x() - 28 + _i * 13, _y + 1 - _q * 9, 1 + 1.6 * _q, false);
        }
        draw_set_colour(c_white);
    };

    /// A pumpkin, glowing. If there's a trick in it, its face flickers green now and then.
    static draw_treat = function(_k)
    {
        var _sly = !_k.open && sly(_k), _s = _k.open ? 1 + 0.2 * (1 - _k.t / 18) : min(1, _k.t / WORD_POP) * (1 + 0.03 * sin(_k.t * 0.13));
        var _a = (!_k.open && TREAT_LIFE - _k.t < WORD_FADE && ((TREAT_LIFE - _k.t) div 8) mod 2 == 0) ? 0.35 : 1;
        gpu_set_blendmode(bm_add);
        draw_set_colour(_sly ? make_colour_rgb(120, 220, 40) : make_colour_rgb(255, 140, 40));
        draw_set_alpha((0.24 + 0.08 * sin(_k.t * 0.21)) * _a);
        draw_circle(_k.x, _k.y - 18, 32 * _s, false);
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_sprite_ext(spr_xmas_lantern, _k.open ? 2 : (_sly ? 1 : 0), _k.x, _k.y + 1, _s, _s, _sly ? sin(_k.t * 1.3) * 5 : 0, c_white, _a);
    };

    static draw_ghost = function(_g)
    {
        var _s = min(1, _g.t / 24), _left = GHOST_STAY - _g.t;
        draw_sprite_ext(spr_xmas_mallow, (_g.t < 45 || (_g.t div 30) mod 3 == 0) ? 1 : 0, _g.x, _g.y + sin(_g.t * 0.1) * 3, _g.face * _s, _s, _g.vx * -3, c_white, (_left < 60 && (_left div 6) mod 2 == 0) ? 0.35 : 0.92);
    };

    /// Before the start: what can be in a pumpkin.
    static draw_tricks = function()
    {
        var _q = min(1, t / 20, notice_t / 10);
        draw_set_colour(make_colour_rgb(10, 4, 20));
        draw_set_alpha(0.8 * _q);
        draw_rectangle(0, 0, 640, 360, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        hud_text(320, 40, "TRICK OR TREAT?", 0.95, fa_center, make_colour_rgb(255, 170, 60), _q);
        body_text(320, 88, "Open the pumpkins with your tongue!", c_white, fa_center);
        for (var _k = 0; _k < 2; _k++)
        {
            var _x = 170 + _k * 300, _hop = abs(sin(t * 0.08)) * 8, _sly = _k == 1 && t mod 60 > 30, _c = (_k == 0) ? make_colour_rgb(255, 210, 110) : make_colour_rgb(170, 240, 90);
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.3 * _q);
            draw_circle_colour(_x, 190, 120, _c, c_black, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(1);
            draw_sprite_ext(spr_xmas_lantern, _sly ? 1 : 0, _x - 52, 232, 1.7 * _q, 1.7 * _q, _sly ? sin(t * 1.3) * 4 : 0, c_white, 1);
            draw_set_colour(_c);
            draw_triangle(_x + 14, 196, _x + 2, 187, _x + 2, 205, false);
            draw_line_width(_x - 12, 196, _x + 3, 196, 6);
            draw_set_colour(c_white);
            if (_k == 0) draw_bubble(_x + 52, 194 - _hop, "A", 1.6 * _q);
            else draw_sprite_ext(spr_xmas_mallow, (t div 24) mod 2, _x + 54, 198 - _hop, 1.5 * _q, 1.5 * _q, 0, c_white, 1);
            hud_text(_x, 122, (_k == 0) ? "TREAT" : "TRICK", 0.55, fa_center, _c, _q);
            body_text(_x, 252, (_k == 0) ? "A letter jumps out." : "A ghost! Its touch swaps", c_white, fa_center);
            body_text(_x, 268, (_k == 0) ? "Be the first to take it!" : "your left and right.", c_white, fa_center);
        }
        body_text(470, 290, "(A trick's face flickers green.)", make_colour_rgb(170, 240, 90), fa_center);
        if (t >= 90) body_text(320, 328, "Jump: go on", make_colour_rgb(170, 180, 220), fa_center);
    };

    /// Behind the garden: an evening in early spring, with the last snow and the first petals falling.
    static draw_garden = function()
    {
        var _c1 = make_colour_rgb(16, 18, 58), _c2 = make_colour_rgb(74, 92, 150), _w = wall_r - wall_l;
        draw_rectangle_colour(0, 0, view_w, view_h, _c1, _c1, _c2, _c2, false);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 40; _i++)
        {
            draw_set_alpha(0.2 + 0.35 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_circle(wall_l + (_i * 137.3) mod _w, roof + (_i * 53.7) mod 220, (_i mod 7 == 0) ? 2 : 1.1, false);
        }
        draw_set_alpha(1);
        draw_sprite_ext(spr_xmas_spring, 0, (view_w - 1024) / 2, floor_y - 410, 1, 1, 0, make_colour_rgb(124, 122, 170), 1);
        for (var _i = 0; _i < 44; _i++)
        {
            var _x = wall_l + (_i * 71.9 + sin(t * 0.012 + _i) * 34 + t * 0.15 + _w) mod _w, _y = roof + (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod (floor_y - roof);
            if (_i mod 2 == 0) { draw_set_alpha(0.45); draw_circle(_x, _y, 1.4 + (_i mod 3) * 0.6, false); continue; }
            var _r = abs(sin(t * 0.04 + _i)) * 2.4 + 0.8;
            draw_set_alpha(0.7);
            draw_set_colour(make_colour_rgb(255, 168, 210));
            draw_ellipse(_x - 3.4, _y - _r, _x + 3.4, _y + _r, false);
            draw_set_colour(c_white);
        }
        draw_set_alpha(1);
    };

    /// Light falls in by the gap that the Queen will come by.
    static draw_gap_glow = function()
    {
        var _x = queen.gap, _a = min(1, queen.t / 30) * (0.3 + 0.12 * sin(t * 0.4)), _c = make_colour_rgb(255, 200, 60);
        gpu_set_blendmode(bm_add);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_colour(_x - 50, roof, _c, _a);
        draw_vertex_colour(_x + 50, roof, _c, _a);
        draw_vertex_colour(_x - 90, roof + 190, _c, 0);
        draw_vertex_colour(_x + 90, roof + 190, _c, 0);
        draw_primitive_end();
        gpu_set_blendmode(bm_normal);
    };

    static draw_queen = function()
    {
        var _q = queen, _f = (t div 3) mod 2, _x = _q.x + _q.face * 10, _y = _q.y - 3 + sin(t * 0.12) * 3, _ang = 0;
        if (_q.state == "aim") { _f = 2; _x += sin(t * 2.4) * 1.6; }
        if (_q.state == "dash")
        {
            _f = 3;
            _ang = (_q.face > 0) ? _q.ang : _q.ang - 180;
            for (var _k = 3; _k >= 1; _k--) draw_sprite_ext(spr_xmas_queen, 3, _x - lengthdir_x(_k * 17, _q.ang), _q.y - lengthdir_y(_k * 17, _q.ang), _q.face, 1, _ang, make_colour_rgb(255, 200, 120), 0.4 - _k * 0.1);
        }
        gpu_set_blendmode(bm_add);
        draw_set_colour((_q.state == "aim" || _q.state == "dash") ? make_colour_rgb(255, 70, 50) : make_colour_rgb(255, 200, 70));
        draw_set_alpha((_q.state == "aim") ? 0.25 + 0.3 * _q.t / QUEEN_AIM : 0.16);
        draw_circle(_q.x, _y, 46, false);
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_sprite_ext(spr_xmas_queen, _f, _x, _y, _q.face, 1, _ang, c_white, 1);
    };

    static flower_colour = function(_f)
    {
        static _cols = [make_colour_rgb(255, 120, 176), make_colour_rgb(250, 84, 84), make_colour_rgb(130, 206, 255), make_colour_rgb(200, 150, 255), make_colour_rgb(255, 214, 96)];
        return _cols[_f.col];
    };

    /// Flower _f: shut; shaking and glowing, about to open; open, with its letter (drawn after it); or shutting.
    static draw_flower = function(_f)
    {
        var _col = flower_colour(_f), _frame = 0, _ang = sin(t * 0.03 + _f.x) * 3, _s = 1;
        if (_f.state == "stir")
        {
            var _q = _f.t / FLOWER_STIR;
            _frame = (_q > 0.45) ? 1 : 0;
            _ang = sin(_f.t * 0.8) * (4 + 9 * _q);
            _s = 1 + 0.2 * _q + 0.05 * sin(_f.t * 0.4);
            gpu_set_blendmode(bm_add);
            draw_set_colour(_col);
            draw_set_alpha((0.2 + 0.25 * _q) * (0.7 + 0.3 * sin(_f.t * 0.35)));
            draw_circle(_f.x, _f.foot - 16, 24 + 12 * _q, false);
            draw_circle(_f.x, _f.foot - 16, 14 + 8 * _q, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        else if (_f.state == "open") _frame = (_f.t < 8 || _f.letter.age > level.life - 40) ? 2 : 3;
        else if (_f.state == "shutting") _frame = (_f.t < 0) ? 3 : ((_f.t < FLOWER_SHUT / 2) ? 2 : 1);
        if (_f.tall) draw_sprite(spr_xmas_stem, 0, _f.x, _f.y);
        else draw_sprite(spr_xmas_leaves, 0, _f.x, _f.y + 1);
        draw_sprite_ext(spr_xmas_bloom, _frame, _f.x, _f.foot, _s, _s, _ang, _col, 1);
    };

    static draw_shroom = function()
    {
        if (is_undefined(shroom)) return;
        var _left = SHROOM_LIFE - shroom.age, _s = min(1, shroom.age / 16) * (1 + 0.06 * sin(t * 0.15));
        var _a = (shroom.by_pid < 0 && _left < WORD_FADE && (_left div 8) mod 2 == 0) ? 0.3 : 1;
        gpu_set_blendmode(bm_add);
        draw_set_colour((shroom.kind == "pepper") ? make_colour_rgb(255, 90, 30) : make_colour_rgb(130, 80, 255));
        draw_set_alpha((0.3 + 0.15 * sin(t * 0.1)) * _a);
        draw_circle(shroom.x, shroom.y - 15, 26 * _s, false);
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_sprite_ext((shroom.kind == "pepper") ? spr_xmas_pepper : spr_xmas_shroom, 0, shroom.x, shroom.y + 1, _s, 2 * min(1, shroom.age / 16) - _s, 0, c_white, _a);
    };

    /// What Mango climbs: a vine of fir and holly down each side, and a wooden beam under the roof.
    static draw_climb = function()
    {
        for (var _y = roof + 8; _y < MANGO_LOW + 40; _y += 32)
        {
            draw_sprite_ext(spr_xmas_vine, 0, wall_l + MANGO_IN - 32, _y, 1, 1, 0, c_white, 1);
            draw_sprite_ext(spr_xmas_vine, 0, wall_r - MANGO_IN + 32, _y, -1, 1, 0, c_white, 1);
        }
        for (var _x = wall_l; _x < wall_r; _x += 96) draw_sprite(spr_xmas_beam, 0, _x, roof);
    };

    static draw_mango = function()
    {
        // Frames: on a vine 0, 1 climbing, 2 aiming, 3 throwing; the same under the beam from 4.
        var _m = mango, _f = (_m.s div 16) mod 2;
        if (_m.aim_t > 0) _f = 2; else if (_m.show_t > 0) _f = 3;
        var _swing = (_m.roof && _f < 2) ? sin(_m.s * 0.1) * 3 : 0;
        draw_sprite_ext(spr_xmas_monkey, _f + (_m.roof ? 4 : 0), _m.x, _m.y, _m.face, 1, _swing, c_white, 1);
    };

    /// Snow-honey over snake _p's head and back, dripping (as the honey in obj_player's Draw).
    static draw_stuck = function(_p)
    {
        var _x = _p.x, _y = _p.y - 3;
        draw_set_colour(make_colour_rgb(255, 184, 26));
        draw_set_alpha(0.85);
        draw_circle(_x, _y - 10, 11, false);
        draw_circle(_x - _p.facing * 9, _y - 4, 8, false);
        for (var _k = 0; _k < 3; _k++) draw_circle(_p.segs[_k][0], _p.segs[_k][1] - 4, 7, false);
        for (var _k = 0; _k < 3; _k++)
        {
            var _dx = _x - 8 + _k * 8, _dl = 4 + ((t div 6 + _k * 3) mod 7);
            draw_line_width(_dx, _y - 4, _dx, _y + _dl, 3);
            draw_circle(_dx, _y + _dl, 2.2, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        for (var _k = -1; _k <= 1; _k++) draw_circle(_x + _k * 7, _y - 16 + abs(_k) * 3, 6, false);
        draw_circle(_x - _p.facing * 13, _y - 9, 5, false);
        // Which key gets it out.
        if (here(_p) && (t div 10) mod 2 == 0) hud_text(clamp(_x, wall_l + 50, wall_r - 50), _p.y - 50, "TAP " + xmas_first_key(key_set(_p), "jump") + "!", 0.42, fa_center, make_colour_rgb(255, 230, 120));
    };

    /// A block, with its side in shadow.
    static draw_solid = function(_s)
    {
        static _shades = [make_colour_rgb(10, 50, 32), make_colour_rgb(86, 12, 52), make_colour_rgb(78, 36, 14), make_colour_rgb(38, 17, 10)];
        static _sprites = [spr_xmas_solid, spr_xmas_solid, spr_xmas_cookiewall, spr_xmas_chocwall];
        draw_set_colour(_shades[_s.look]);
        draw_rectangle(_s.x2, _s.y1 + 9, _s.x2 + 8, _s.y2, false);
        draw_set_colour(c_white);
        for (var _y = _s.y1; _y < _s.y2; _y += 32) for (var _x = _s.x1; _x < _s.x2; _x += 32) draw_sprite_part(_sprites[_s.look], (_s.look == 1) ? 1 : 0, 0, 0, min(32, _s.x2 - _x), min(32, _s.y2 - _y), _x, _y);
    };

    /// A platform of bricks with a side in shadow below and to the right of it (the floor: down to the edge).
    static draw_ledge = function(_l)
    {
        var _y2 = _l.y + WORD_BRICK, _d = 9;
        if (_l.y == floor_y)
        {
            draw_set_colour(_l.shade[0]);
            draw_rectangle(_l.x1, _y2, _l.x2, view_h, false);
        }
        else
        {
            draw_set_colour(_l.shade[0]);
            draw_triangle(_l.x1, _y2, _l.x1 + _d, _y2 + _d, _l.x2, _y2, false);
            draw_triangle(_l.x2, _y2, _l.x1 + _d, _y2 + _d, _l.x2 + _d, _y2 + _d, false);
            draw_set_colour(_l.shade[1]);
            draw_triangle(_l.x2, _l.y, _l.x2 + _d, _l.y + _d, _l.x2, _y2, false);
            draw_triangle(_l.x2, _y2, _l.x2 + _d, _l.y + _d, _l.x2 + _d, _y2 + _d, false);
        }
        draw_set_colour(c_white);
        for (var _x = _l.x1; _x < _l.x2; _x += TILE) draw_sprite_part(_l.brick, 0, 0, 0, min(TILE, _l.x2 - _x), WORD_BRICK, _x, _l.y);
    };

    static slot_colour = function(_slot) { return make_colour_hsv((_slot * 47 + 250) mod 256, 190, 245); };

    /// Player _pid's wall, with its snake at the top and its word down it.
    static draw_wall = function(_pid)
    {
        var _x = (_pid == 0) ? 0 : WORD_RIGHT, _p = snakes[_pid];
        for (var _k = 0; _k < 2; _k++) for (var _y = WORD_TOP; _y < WORD_H; _y += TILE) draw_sprite(level.wall, 0, _x + _k * TILE, _y);
        // (The left wall's side is in shadow, as the platforms' are.)
        if (_pid == 0)
        {
            draw_set_colour(level.shade[2]);
            draw_rectangle(WORD_LEFT, WORD_TOP, WORD_LEFT + 5, floor_y / zoom - 1, false);
        }
        draw_set_colour(c_black);
        draw_set_alpha(0.45);
        var _n = string_length(word), _cx = slot_x(_pid);
        draw_roundrect_ext(_cx - 27, 48, _cx + 27, slot_y(_n - 1) + 30, 26, 26, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_sprite_ext(obj_game.xmas.snakes[_p.who].head, (winner == _pid) ? 2 : ((winner >= 0) ? 3 : 0), _cx, 74, (_pid == 0) ? 1 : -1, 1, 0, c_white, 1);
        for (var _i = 0; _i < _n; _i++)
        {
            var _in = _p.shown[_i];
            if (_in == 0) { draw_sprite_ext(spr_orb, 0, _cx, slot_y(_i), 1.3, 1.3, 0, make_colour_rgb(90, 100, 140), 0.75); continue; }
            var _hop = (winner == _pid) ? sin(t * 0.2 + _i * 0.8) * 4 : 0;
            draw_bubble(_cx, slot_y(_i) + _hop, string_char_at(word, _i + 1), 1.3 + max(0, 1 - _in / 14) * 0.5, slot_colour(_i));
        }
    };

    /// Letter _ch in a glass bubble; with a colour _col, the glass is filled with it.
    static draw_bubble = function(_x, _y, _ch, _scale, _col = undefined, _alpha = 1)
    {
        draw_sprite_ext(spr_orb, 0, _x, _y, _scale, _scale, 0, c_white, _alpha);
        if (!is_undefined(_col))
        {
            draw_set_alpha(0.8 * _alpha);
            draw_circle_colour(_x, _y, 14 * _scale, _col, merge_colour(_col, c_black, 0.25), false);
            draw_set_alpha(0.75 * _alpha);
            draw_set_colour(c_white);
            draw_ellipse(_x - 9 * _scale, _y - 11 * _scale, _x - 2 * _scale, _y - 6 * _scale, false);
            draw_set_alpha(1);
        }
        hud_text(_x, _y - 11 * _scale, _ch, 0.55 * _scale, fa_center, c_white, _alpha);
    };

    static draw_letter = function(_l)
    {
        // It grows as it appears, and blinks before it goes.
        var _q = min(1, _l.age / WORD_POP), _left = level.life - _l.age;
        var _a = (_l.by_pid < 0 && _left < WORD_FADE && (_left div 8) mod 2 == 0) ? 0.3 : 1;
        if (_q >= 1)
        {
            gpu_set_blendmode(bm_add);
            draw_set_colour(make_colour_rgb(80, 160, 255));
            draw_set_alpha((0.25 + 0.1 * sin(_l.bob * 2)) * _a);
            draw_circle(_l.x, _l.y, 20, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        draw_bubble(_l.x, _l.y, _l.ch, _q * letter_size(), undefined, _a * ((_q < 1) ? 0.6 : 1));
    };

    /// Snake _p, as obj_player draws itself.
    static draw_snake = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who];
        var _moving = abs(_p.vx) > 0.3 && _p.ground;
        var _al = (_p.safe_t > 0 && (_p.safe_t div 5) mod 2 == 0) ? 0.35 : 1, _tint = _p.dipped ? make_colour_rgb(150, 88, 56) : c_white;
        for (var _k = _p.len; _k >= 1; _k--)
        {
            var _q = _p.segs[_k - 1], _tail = _k == _p.len;
            var _s = 1 - _k / (_p.len + 2) * 0.45 + (_tail ? 0.2 : 0);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _q[0], _q[1] + (_moving ? sin(t * 0.35 + _k * 1.1) * 1.5 : 0), _s, _s, 0, _tint, _al);
        }
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_p.tongue_t > 0 || winner == _p.pid) _f = 2; else if (winner >= 0 || _p.honey_t > 0 || _p.out_t > 0) _f = 3;
        draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3 + (_moving ? sin(t * 0.4) : 0), _p.facing, 1, _p.out_t * 20, _tint, _al);
        if (_p.tongue_len > 0)
        {
            var _mx = mouth_x(_p), _my = _p.y + 6, _d = _p.facing, _tx = _mx + _d * _p.tongue_len, _k = tongue_size(_p);
            draw_set_colour(make_colour_rgb(140, 10, 40));
            draw_line_width(_mx, _my, _tx, _my, 5 * _k);
            draw_set_colour((_k > 1) ? make_colour_rgb(255, 84, 50) : make_colour_rgb(255, 90, 130));
            draw_line_width(_mx, _my - 1, _tx, _my - 1, 3 * _k);
            draw_line_width(_tx, _my, _tx + _d * WORD_FORK * _k, _my - 5 * _k, 3 * _k);
            draw_line_width(_tx, _my, _tx + _d * WORD_FORK * _k, _my + 5 * _k, 3 * _k);
            draw_set_colour(c_white);
        }
        if (_p.honey_t > 0 && winner < 0) { draw_stuck(_p); return; }
        // Left and right swapped: its head spins.
        if (_p.swap_t > 0)
        {
            draw_set_colour(make_colour_rgb(190, 255, 120));
            for (var _k = 0; _k < 9; _k++) draw_circle(_p.x + dcos(t * 9 + _k * 40) * (5 + _k * 1.5), _p.y - 21 + dsin(t * 9 + _k * 40) * (1.6 + _k * 0.5), 0.8 + _k * 0.17, false);
            draw_set_colour(c_white);
        }
        // How long the mushrooms still work.
        var _by = _p.y - 32;
        for (var _k = 0; _k < 2; _k++)
        {
            var _part = (_k == 0) ? _p.fast_t / SHROOM_FAST : _p.long_t / PEPPER_LONG;
            if (_part <= 0) continue;
            draw_set_colour(make_colour_rgb(20, 14, 60));
            draw_rectangle(_p.x - 17, _by, _p.x + 17, _by + 5, false);
            draw_set_colour(shroom_colour((_k == 0) ? "magic" : "pepper"));
            draw_rectangle(_p.x - 16, _by + 1, _p.x - 16 + 32 * _part, _by + 4, false);
            draw_set_colour(c_white);
            _by += 6;
        }
        // (What it says takes the place of its P1 / P2.)
        var _side = max(50 * zoom, string_length(_p.note) * text_size(5.4));
        if (_p.note_t > 0) hud_text(clamp(_p.x, wall_l + _side, wall_r - _side), max(roof + 2, _p.y - 48 * lerp(1, zoom, 0.4)), _p.note, text_size(0.42), fa_center, _p.note_col, min(1, _p.note_t / 15));
        else hud_text(_p.x, max(roof + 2, _p.y - 42 * lerp(1, zoom, 0.4)), label(_p.pid), text_size(0.3), fa_center, _sn.colour);
    };

    /// The strip at the top: who is on which side, and what to find.
    static draw_strip = function()
    {
        draw_set_colour(make_colour_rgb(8, 8, 26));
        draw_rectangle(0, 0, WORD_W, WORD_TOP - 1, false);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 2; _i++)
        {
            var _sn = obj_game.xmas.snakes[snakes[_i].who];
            hud_text((_i == 0) ? 10 : WORD_W - 10, 8, (_i == 0) ? label(0) + " " + _sn.name : _sn.name + " " + label(1), 0.5, (_i == 0) ? fa_left : fa_right, _sn.colour);
        }
        hud_text(WORD_W / 2, 8, level.find, 0.5, fa_center, make_colour_rgb(255, 230, 120));
    };

    static draw_over = function()
    {
        var _score = "LEVELS WON:  PETO " + string(xmas_word_wins(0)) + " - " + string(xmas_word_wins(1)) + " SOCKEE";
        if (!draw_results(obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", is_last() ? "AND THE CHAMPION IS..." : "LEVEL " + string(level_at + 2), _score, !is_last())) return;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _text = "";
            for (var _k = 1; _k <= string_length(word); _k++) _text += letter_is_guessed(_p.got, string_char_at(word, _k)) ? string_char_at(word, _k) : "-";
            draw_result(_i, _p.who, winner == _i, false, _text);
        }
        body_text(320, 104, "The word was " + word + ".", c_white, fa_center);
    };

    /// The champion's page: a roll of drums, then the snake with the most levels on top, in the light, with the
    /// other one below it, and who won which level.
    static draw_champion = function()
    {
        var _c1 = make_colour_rgb(14, 10, 48), _c2 = make_colour_rgb(74, 34, 104), _snakes = obj_game.xmas.snakes, _t = crown_t - CROWN_ROLL;
        draw_rectangle_colour(0, 0, 640, 360, _c1, _c1, _c2, _c2, false);
        draw_set_colour(c_white);
        if (_t < 0)
        {
            // The light goes from one to the other, faster and faster.
            var _lit = floor(power(crown_t / CROWN_ROLL, 2) * 9) mod 2;
            hud_text(320, 60, "AND THE", 0.6, fa_center, make_colour_rgb(190, 210, 255));
            hud_text(320, 88, "WORDSOLVER CHAMPION", 0.9, fa_center, make_colour_rgb(255, 230, 120));
            hud_text(320, 126, "IS...", 0.6, fa_center, make_colour_rgb(190, 210, 255));
            for (var _i = 0; _i < 2; _i++)
            {
                var _x = 220 + _i * 200, _on = _lit == _i;
                if (_on) champion_light(_x, 236, 70);
                draw_sprite_ext(_snakes[_i].head, 0, _x + random_range(-1, 1), 236, (1 - _i * 2) * 2.4, 2.4, 0, _on ? c_white : make_colour_rgb(80, 74, 120), 1);
                hud_text(_x, 290, _snakes[_i].name, 0.5, fa_center, _on ? _snakes[_i].colour : make_colour_rgb(110, 104, 150));
            }
            return;
        }
        var _who = xmas_word_champion(), _best = _snakes[_who], _other = _snakes[1 - _who], _in = min(1, _t / 14);
        // Rays of light behind it, turning slowly.
        gpu_set_blendmode(bm_add);
        draw_set_colour(make_colour_rgb(255, 190, 80));
        draw_set_alpha(0.1);
        for (var _k = 0; _k < 12; _k++)
        {
            var _d = _k * 30 + _t * 0.25;
            draw_triangle(320, 176, 320 + lengthdir_x(460, _d - 6), 176 + lengthdir_y(460, _d - 6), 320 + lengthdir_x(460, _d + 6), 176 + lengthdir_y(460, _d + 6), false);
        }
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        champion_light(320, 176, 110);
        // Paper falls behind it all.
        for (var _i = 0; _i < 46; _i++)
        {
            var _x = (_i * 71.3 + sin(_t * 0.03 + _i) * 16 + 640) mod 640, _y = (_i * 47.9 + _t * (0.9 + (_i mod 4) * 0.25)) mod 380 - 10, _w = 1 + 3 * abs(sin(_t * 0.08 + _i));
            draw_set_alpha(0.8 * min(1, _t / 60));
            draw_set_colour(make_colour_hsv((_i * 37) mod 256, 160, 255));
            draw_rectangle(_x - _w, _y - 2, _x + _w, _y + 2, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
        xmas_rainbow_text(320, 24, "WORDSOLVER CHAMPION", 0.9);
        hud_text(320, 57, _best.name + "!", 0.8 + 0.6 * (1 - _in), fa_center, _best.colour);
        // The steps they stand on: gold, with the snow on them.
        champion_step(250, 390, 224, "1", make_colour_rgb(240, 180, 50));
        champion_step(396, 486, 246, "2", make_colour_rgb(150, 160, 190));
        var _hop = abs(sin(_t * 0.09)) * 8;
        draw_sprite_ext(_best.head, 2, 320, 184 - _hop, 2.9 * _in, 2.9 * _in, sin(_t * 0.09) * 5, c_white, 1);
        draw_sprite_ext(_other.head, 0, 441, 226, -1.5, 1.5, 0, c_white, 1);
        draw_sprite_ext(spr_xmas_cup, 0, 199, 222 + sin(_t * 0.06) * 3, 2, 2, 0, c_white, 1);
        // Who won which level.
        var _won = obj_game.xmas.word_won, _n = array_length(_won);
        for (var _i = 0; _i < _n; _i++)
        {
            var _x = 320 + (_i - (_n - 1) / 2) * 54, _sn = _snakes[_won[_i].who];
            hud_text(_x - 15, 293, string(_won[_i].at + 1), 0.36, fa_center, make_colour_rgb(190, 210, 255));
            draw_sprite_ext(_sn.head, (_won[_i].who == _who) ? 2 : 0, _x + 8, 304, 0.8, 0.8, 0, c_white, 1);
        }
        var _a = xmas_word_wins(0), _b = xmas_word_wins(1);
        body_text(320, 320, (_a == _b) ? "As many levels each, so the last one decides!" : "Levels won: Peto " + string(_a) + ", Sockee " + string(_b), c_white, fa_center);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _q = bits[_i];
            draw_set_colour(_q.col);
            draw_set_alpha(_q.life / _q.full);
            draw_circle(_q.x, _q.y, _q.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        if (_t > 90 && (obj_game.frame div 25) mod 2 == 0) hud_text(320, 339, xmas_hint_key("ENTER", "A") + ": BACK TO " + after_crown(), 0.38, fa_center);
    };

    static champion_light = function(_x, _y, _r)
    {
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.55);
        draw_circle_colour(_x, _y, _r, make_colour_rgb(255, 200, 100), c_black, false);
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// A step of the stage, from _x1 to _x2, with its top at _y.
    static champion_step = function(_x1, _x2, _y, _text, _col)
    {
        var _dark = merge_colour(_col, c_black, 0.45);
        draw_rectangle_colour(_x1, _y, _x2, 276, _col, _col, _dark, _dark, false);
        draw_set_colour(make_colour_rgb(232, 240, 255));
        draw_roundrect_ext(_x1 - 4, _y - 3, _x2 + 4, _y + 6, 8, 8, false);
        draw_set_colour(c_white);
        hud_text((_x1 + _x2) / 2, _y + 10, _text, 0.6, fa_center);
    };

    build();
    // (Mango starts on either side.)
    if (irandom(1) == 1) { mango.s = mango_way() - mango.s; mango.to = mango_way() - mango.to; }
    place_mango();
}
