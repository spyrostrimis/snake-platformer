/// Levels are built in code from a few shapes: ground, blocks, logs, spikes and spawns.
/// Every level, word and creature here is original.

function lvl_create(_name, _w, _h, _music, _sky_top, _sky_bottom)
{
    var _grid = array_create(_w);
    for (var _x = 0; _x < _w; _x++) _grid[_x] = array_create(_h, T_EMPTY);
    // bg_tint colours the parallax scenery; vine_odds: a vine under 1 in (vine_odds + 1) ledge tiles.
    // tileset, bg (far / top / near parallax pictures), cloud_drift and deco ("jungle" or "cave")
    // let a level look completely different, like the cavern. mushrooms: false leaves them out;
    // dark (0 to 1) lays a shadow of colour dark_col over the view, lit by torches, crystals
    // and the snakes. swim: "surface" (snakes float at the top of water) or "free" (deep water:
    // they swim anywhere). rocks: areas drawn with the rock tiles (lvl_rock).
    return { name: _name, w: _w, h: _h, grid: _grid, spawns: [], music: _music, sky_top: _sky_top, sky_bottom: _sky_bottom, arena: [0, 0],
             bg_tint: c_white, vine_odds: 3, tileset: ts_jungle, bg: [spr_bg_mountains, spr_bg_clouds, spr_bg_hills],
             cloud_drift: 1, deco: "jungle", mushrooms: true, dark: 0, dark_col: make_colour_rgb(10, 4, 16),
             water: [], currents: [], swim: "surface", rocks: [], shore: [0, 0],
             vertical: false, perches: [], monkey_hide: [0, 0], mud: [], shift: undefined };
}

/// Sticky mud in tiles _x1.._x2, rows _y1.._y2 (the top row is the surface; put ground under
/// it). A snake in it sinks slowly and can't jump; a boost pulls it out (see obj_player).
function lvl_mud(_l, _x1, _y1, _x2, _y2)
{
    array_push(_l.mud, [_x1, _y1, _x2, _y2]);
}

/// A flock of fireflies (obj_fireflies) drifting round tile (_tx, _ty): a pool of blue light
/// in a dark level.
function lvl_flies(_l, _tx, _ty)
{
    array_push(_l.spawns, { kind: "fireflies", tx: _tx, ty: _ty });
}

/// A slapping ivy (obj_ivy) hanging from the bottom of the solid tile (_tx, _ty).
function lvl_ivy(_l, _tx, _ty)
{
    array_push(_l.spawns, { kind: "ivy", tx: _tx, ty: _ty });
}

/// Water in tiles _x1.._x2, rows _y1.._y2 (the top row is the surface). Snakes float and swim
/// in it; it doesn't block anything.
function lvl_water(_l, _x1, _y1, _x2, _y2)
{
    array_push(_l.water, [_x1, _y1, _x2, _y2]);
}

/// A current in tiles _x1.._x2, rows _y1.._y2 that drags snakes by (_vx, _vy) pixels a step:
/// sideways in a lake, upwards in a water spout, downwards in a waterfall.
function lvl_current(_l, _x1, _y1, _x2, _y2, _vx, _vy)
{
    array_push(_l.currents, { x1: _x1 * TILE, y1: _y1 * TILE, x2: (_x2 + 1) * TILE, y2: (_y2 + 1) * TILE, vx: _vx, vy: _vy });
}

/// Solid rock in tiles _x1.._x2, rows _y1.._y2 (the level's tileset needs rock tiles after
/// its first 11, like ts_beach2): coastal rocks to climb on the beach.
function lvl_rock(_l, _x1, _y1, _x2, _y2)
{
    lvl_rect(_l, _x1, _y1, _x2, _y2, T_SOLID);
    array_push(_l.rocks, [_x1, _y1, _x2, _y2]);
}

function lvl_rect(_l, _x1, _y1, _x2, _y2, _t)
{
    for (var _x = max(0, _x1); _x <= min(_l.w - 1, _x2); _x++)
        for (var _y = max(0, _y1); _y <= min(_l.h - 1, _y2); _y++) _l.grid[_x][_y] = _t;
}

/// Solid ground from row _top down to the bottom.
function lvl_ground(_l, _x1, _x2, _top)
{
    lvl_rect(_l, _x1, _top, _x2, _l.h - 1, T_SOLID);
}

function lvl_put(_l, _kind, _tx, _ty)
{
    array_push(_l.spawns, { kind: _kind, tx: _tx, ty: _ty });
}

/// A combo spot (obj_combo_spot) on the floor under tile (_tx, _ty): THE SLINGSHOT (_type
/// "sling") or SNUG-ATTACK ("snug"), throwing towards side _dir, for _goal: "gem" (a super gem
/// on the ledge _land = [x1, x2, row]: tiles x1..x2 whose tops are at row), "switch" or "boss".
/// Alone, the partner is delivered there in a crate.
function lvl_combo(_l, _type, _tx, _ty, _dir, _goal, _land = undefined)
{
    var _s = { kind: "combo", tx: _tx, ty: _ty, type: _type, dir: _dir, goal: _goal, land_x1: 0, land_x2: 0, land_top: 0 };
    if (!is_undefined(_land))
    {
        _s.land_x1 = _land[0] * TILE + 2;
        _s.land_x2 = (_land[1] + 1) * TILE - 2;
        _s.land_top = _land[2] * TILE;
    }
    array_push(_l.spawns, _s);
}

/// A log gate (obj_gate) _rows tiles tall in column _tx, its foot on the floor under row _ty.
/// A switch (lvl_put "switch") opens it.
function lvl_gate(_l, _tx, _ty, _rows)
{
    array_push(_l.spawns, { kind: "gate", tx: _tx, ty: _ty, rows: _rows });
}

/// The pirate ship (obj_ship) centred on tile column _tx with its waterline at the top of row
/// _ty; _hull = [x1, y1, x2, y2] tiles are solid while it floats; _door = [tx, ty] is where the
/// exit shows once it sinks.
function lvl_ship(_l, _tx, _ty, _hull, _door)
{
    array_push(_l.spawns, { kind: "ship", tx: _tx, ty: _ty, hull: _hull, door: _door });
}

/// A perch for Mango the monkey (obj_monkey): his rock on the floor under tile (_tx, _ty).
/// Add them from the bottom of the level up.
function lvl_perch(_l, _tx, _ty)
{
    array_push(_l.perches, [_tx * TILE + 16, (_ty + 1) * TILE]);
}

/// A fire pipe (obj_firepipe) in the rock at tile (_tx, _ty), breathing fire _len tiles towards
/// side _dir; _phase sets when in its cycle (200 steps) it starts. Its tile is solid (T_PIPE):
/// snakes stand on the machine.
function lvl_pipe(_l, _tx, _ty, _dir, _len, _phase)
{
    _l.grid[_tx][_ty] = T_PIPE;
    array_push(_l.spawns, { kind: "firepipe", tx: _tx, ty: _ty, dir: _dir, len: _len, phase: _phase });
}

/// A crack dripping lava (obj_dripper) in the ceiling right above tile (_tx, _ty).
function lvl_drip(_l, _tx, _ty, _phase)
{
    array_push(_l.spawns, { kind: "dripper", tx: _tx, ty: _ty, phase: _phase });
}

function lvl_gems(_l, _x1, _x2, _ty)
{
    for (var _x = _x1; _x <= _x2; _x++) lvl_put(_l, "gem", _x, _ty);
}

/// Level 1: a sunny meadow of hills, logs, a hidden alcove and a few pits.
function level_greenleaf()
{
    var L = lvl_create("GREENLEAF GROVE", 170, 15, "", make_colour_rgb(22, 40, 140), make_colour_rgb(96, 168, 236));
    lvl_ground(L, 0, 24, 11);
    lvl_put(L, "start", 3, 10);
    lvl_gems(L, 7, 11, 9);
    lvl_put(L, "bug", 16, 10);
    lvl_put(L, "letter", 20, 8);

    lvl_ground(L, 28, 44, 11);
    lvl_rect(L, 33, 9, 37, 10, T_SOLID);
    lvl_rect(L, 30, 6, 35, 6, T_ONEWAY);
    lvl_put(L, "letter", 32, 5);
    lvl_put(L, "gem", 34, 5);
    lvl_put(L, "bug", 40, 10);
    lvl_put(L, "spring", 43, 10);

    lvl_rect(L, 46, 4, 52, 5, T_SOLID);
    lvl_put(L, "letter", 49, 3);
    lvl_put(L, "egg", 47, 3);
    lvl_ground(L, 45, 72, 11);
    lvl_put(L, "bee", 55, 7);
    lvl_put(L, "letter", 58, 10);

    // A sealed alcove: roll into the cracked wall to break in.
    lvl_rect(L, 63, 8, 63, 10, T_CRACK);
    lvl_rect(L, 63, 7, 69, 7, T_SOLID);
    lvl_rect(L, 69, 8, 69, 10, T_SOLID);
    lvl_put(L, "letter", 66, 10);
    lvl_put(L, "gem", 65, 10);
    lvl_put(L, "gem", 67, 10);

    lvl_ground(L, 73, 82, 11);
    lvl_put(L, "flag", 75, 10);
    lvl_put(L, "super_egg", 77, 10);    // two players only
    lvl_put(L, "letter", 79, 7);
    lvl_rect(L, 85, 9, 88, 9, T_ONEWAY);
    lvl_rect(L, 91, 7, 94, 7, T_ONEWAY);
    lvl_put(L, "letter", 92, 6);
    lvl_put(L, "bee", 89, 5);
    lvl_gems(L, 85, 88, 8);

    lvl_ground(L, 97, 122, 11);
    lvl_rect(L, 103, 10, 105, 10, T_SPIKES);
    lvl_rect(L, 108, 8, 112, 10, T_SOLID);
    lvl_put(L, "bug", 100, 10);
    lvl_put(L, "bug", 116, 10);
    lvl_put(L, "letter", 110, 7);
    lvl_put(L, "letter", 119, 10);
    lvl_put(L, "egg", 114, 10);
    lvl_put(L, "spring", 121, 10);

    lvl_ground(L, 127, 169, 11);
    lvl_rect(L, 128, 8, 130, 8, T_ONEWAY);   // a step up to the high log (5 tiles is out of jump reach)
    lvl_rect(L, 132, 6, 137, 6, T_ONEWAY);
    lvl_put(L, "letter", 134, 5);
    lvl_put(L, "bee", 140, 7);
    lvl_put(L, "flag", 143, 10);        // a checkpoint just before the boss
    lvl_put(L, "letter", 145, 10);

    // Boss arena: Big Cheese guards the exit and one letter of the word.
    L.arena = [146, 169];   // he roams right up to the end of the level, past the door
    lvl_rect(L, 151, 8, 155, 8, T_ONEWAY);
    lvl_put(L, "boss_mouse", 158, 10);
    lvl_put(L, "door", 165, 10);
    return L;
}

/// Level 2: a purple-sky climb of pillars, springs, a secret floor and more bees.
function level_mushroom()
{
    var L = lvl_create("MUSHROOM HEIGHTS", 150, 15, "", make_colour_rgb(58, 26, 106), make_colour_rgb(228, 122, 184));
    lvl_ground(L, 0, 18, 11);
    lvl_put(L, "start", 3, 10);
    // A dip in the meadow under a ledge high in the sky with a super gem: too high to jump
    // (9 tiles above the dip, 8 above the meadow), only THE SLINGSHOT gets a snake up there.
    lvl_rect(L, 5, 11, 18, 11, T_EMPTY);
    lvl_rect(L, 7, 3, 11, 3, T_SOLID);
    lvl_put(L, "super_gem", 9, 2);
    lvl_put(L, "gem", 8, 2);
    lvl_put(L, "gem", 10, 2);
    lvl_combo(L, "sling", 15, 11, -1, "gem", [7, 11, 3]);
    lvl_put(L, "bug", 13, 11);
    lvl_put(L, "letter", 15, 10);

    lvl_ground(L, 22, 30, 11);
    lvl_put(L, "spring", 29, 10);
    lvl_rect(L, 32, 7, 36, 14, T_SOLID);
    lvl_put(L, "letter", 34, 6);

    // A secret room under cracked floor: drop onto it as a ball.
    lvl_ground(L, 37, 50, 11);
    lvl_rect(L, 46, 12, 50, 13, T_EMPTY);
    lvl_rect(L, 47, 11, 49, 11, T_CRACK);
    lvl_put(L, "letter", 48, 13);
    lvl_put(L, "gem", 47, 13);
    lvl_put(L, "gem", 49, 13);
    lvl_rect(L, 39, 8, 43, 8, T_ONEWAY);
    lvl_put(L, "letter", 41, 7);
    lvl_put(L, "bee", 45, 6);

    lvl_ground(L, 51, 70, 11);
    lvl_put(L, "spring", 53, 10);
    lvl_rect(L, 55, 5, 56, 10, T_SOLID);
    lvl_rect(L, 58, 5, 62, 5, T_ONEWAY);
    lvl_put(L, "letter", 60, 4);
    // A spring on the far side of the tall wall, so it can be climbed again from the right.
    lvl_put(L, "spring", 63, 10);
    lvl_put(L, "bug", 64, 10);
    lvl_put(L, "bee", 67, 6);
    lvl_rect(L, 72, 9, 73, 9, T_ONEWAY);

    lvl_ground(L, 75, 95, 9);
    lvl_put(L, "flag", 77, 8);
    lvl_put(L, "super_egg", 86, 8);     // two players only
    lvl_rect(L, 82, 8, 84, 8, T_SPIKES);
    lvl_put(L, "letter", 88, 8);
    lvl_put(L, "letter", 93, 8);
    lvl_put(L, "bug", 91, 8);
    lvl_gems(L, 79, 81, 6);

    lvl_ground(L, 96, 111, 11);
    lvl_rect(L, 99, 7, 104, 7, T_ONEWAY);
    lvl_put(L, "letter", 101, 6);
    lvl_put(L, "bee", 106, 5);
    lvl_put(L, "spring", 110, 10);
    lvl_rect(L, 112, 6, 114, 14, T_SOLID);
    lvl_put(L, "letter", 113, 5);
    lvl_put(L, "egg", 112, 5);

    lvl_ground(L, 115, 149, 11);
    // A spring back up onto the pillar, so a missed glide over the room below can be retried.
    lvl_put(L, "spring", 116, 10);
    lvl_put(L, "bug", 120, 10);
    lvl_rect(L, 126, 8, 126, 10, T_CRACK);
    lvl_rect(L, 126, 7, 131, 7, T_SOLID);
    lvl_rect(L, 131, 8, 131, 10, T_SOLID);
    lvl_put(L, "letter", 128, 10);

    // Boss arena: the Hothead Hen guards the exit and one letter of the word.
    L.arena = [132, 146];
    lvl_rect(L, 137, 7, 141, 7, T_ONEWAY);
    lvl_put(L, "egg", 144, 10);
    lvl_put(L, "boss_hen", 141, 10);
    lvl_put(L, "door", 148, 10);
    return L;
}

/// Level 3: deep in the jungle under a dark green canopy, thick with vines.
/// Climbing branches, a canopy reached by spring, root steps and a hidden hollow,
/// then the wild cat's clearing. Heights stay within a jump (4 tiles) or a spring (7).
function level_tangleroot()
{
    var L = lvl_create("TANGLEROOT DEPTHS", 168, 15, "", make_colour_rgb(6, 28, 24), make_colour_rgb(34, 86, 52));
    L.bg_tint = make_colour_rgb(90, 150, 105);
    L.vine_odds = 1;

    lvl_ground(L, 0, 20, 11);
    lvl_put(L, "start", 3, 10);
    lvl_gems(L, 6, 9, 9);
    lvl_put(L, "bug", 14, 10);
    lvl_put(L, "letter", 18, 10);

    // A small pit, then two branches climbing up a tree.
    lvl_ground(L, 24, 40, 11);
    lvl_rect(L, 26, 8, 29, 8, T_ONEWAY);
    lvl_rect(L, 31, 5, 34, 5, T_ONEWAY);
    lvl_put(L, "gem", 27, 7);
    lvl_put(L, "letter", 33, 4);
    lvl_put(L, "bee", 37, 7);

    // A wide pit with one branch to hop across on.
    lvl_rect(L, 42, 9, 44, 9, T_ONEWAY);
    lvl_put(L, "gem", 43, 8);

    lvl_ground(L, 46, 85, 11);
    lvl_rect(L, 50, 8, 54, 10, T_SOLID);
    lvl_put(L, "letter", 52, 7);
    lvl_put(L, "bee", 57, 7);
    lvl_rect(L, 58, 10, 60, 10, T_SPIKES);
    lvl_put(L, "bug", 63, 10);
    // A spring up to the high canopy (7 tiles up).
    lvl_put(L, "spring", 68, 10);
    lvl_put(L, "letter", 66, 7);
    lvl_rect(L, 70, 4, 76, 4, T_ONEWAY);
    lvl_put(L, "egg", 71, 3);
    lvl_put(L, "letter", 73, 3);
    lvl_gems(L, 74, 75, 3);
    lvl_put(L, "flag", 80, 10);
    lvl_put(L, "super_egg", 83, 10);    // two players only

    // Root steps rising out of a pit, then a drop with a branch to climb back.
    lvl_ground(L, 89, 94, 11);
    lvl_ground(L, 95, 100, 9);
    lvl_ground(L, 101, 106, 7);
    lvl_put(L, "bug", 92, 10);
    lvl_put(L, "letter", 98, 8);
    lvl_put(L, "bee", 100, 5);
    lvl_put(L, "letter", 104, 6);
    lvl_rect(L, 108, 9, 109, 9, T_ONEWAY);

    lvl_ground(L, 107, 167, 11);
    lvl_put(L, "bug", 110, 10);
    lvl_put(L, "letter", 112, 10);

    // A hollow tree: roll into the cracked bark to get in.
    lvl_rect(L, 116, 8, 116, 10, T_CRACK);
    lvl_rect(L, 116, 7, 121, 7, T_SOLID);
    lvl_rect(L, 121, 8, 121, 10, T_SOLID);
    lvl_put(L, "letter", 118, 10);
    lvl_put(L, "gem", 119, 10);

    // Thorns under a branch.
    lvl_rect(L, 125, 10, 126, 10, T_SPIKES);
    lvl_rect(L, 124, 7, 128, 7, T_ONEWAY);
    lvl_put(L, "letter", 126, 6);
    lvl_gems(L, 124, 125, 6);
    lvl_put(L, "bee", 129, 6);
    lvl_put(L, "flag", 132, 10);
    lvl_put(L, "egg", 133, 10);

    // Boss clearing: Wild Whiskers guards the exit and one letter of the word.
    // Two low branches to jump onto when she pounces.
    L.arena = [136, 158];
    lvl_rect(L, 140, 8, 143, 8, T_ONEWAY);
    lvl_rect(L, 150, 8, 153, 8, T_ONEWAY);
    lvl_put(L, "boss_cat", 154, 10);
    lvl_put(L, "door", 162, 10);
    return L;
}

/// Level 4: down into a cavern, brown to orange. A rock ceiling all the way, narrow tunnels
/// (one with cracked rock to roll through), bats hanging from the roof, loose rocks that
/// drop when you pass, and Big Diggs the mole at the end.
/// Reach: every step is within a jump (4 tiles), every pit at most 3 wide, and a jump never
/// needs more headroom than the ceiling gives.
function level_emberstone()
{
    var L = lvl_create("EMBERSTONE CAVERN", 160, 15, "", make_colour_rgb(40, 18, 6), make_colour_rgb(190, 92, 30));
    L.tileset = ts_cave;
    L.bg = [spr_bg_cave_far, spr_bg_cave_top, spr_bg_cave_near];
    L.cloud_drift = 0;
    L.deco = "cave";
    L.vine_odds = 1;

    // The cave roof over the whole level (rows 0-1), lower in places below.
    lvl_rect(L, 0, 0, 159, 1, T_SOLID);

    // ---- The way in ----
    lvl_rect(L, 0, 2, 24, 2, T_SOLID);
    lvl_ground(L, 0, 24, 11);
    lvl_put(L, "start", 3, 10);
    lvl_gems(L, 6, 9, 9);
    lvl_put(L, "letter", 12, 10);
    lvl_put(L, "rockfall", 16, 3);
    lvl_put(L, "bat", 21, 3);

    // ---- Tunnel 1: a long, low crawl (one tile high: no jumping in here) ----
    lvl_rect(L, 25, 0, 36, 9, T_SOLID);
    lvl_ground(L, 25, 36, 11);
    lvl_gems(L, 27, 29, 10);
    lvl_gems(L, 33, 35, 10);

    // ---- A tall chamber with a pit, a plank and bats ----
    lvl_ground(L, 37, 43, 11);
    lvl_ground(L, 47, 60, 11);
    lvl_rect(L, 49, 7, 52, 7, T_ONEWAY);
    lvl_put(L, "letter", 50, 6);
    lvl_put(L, "rockfall", 41, 2);
    lvl_put(L, "letter", 40, 8);
    lvl_put(L, "bat", 45, 2);
    lvl_put(L, "rockfall", 55, 2);
    lvl_put(L, "letter", 56, 8);
    lvl_put(L, "bug", 57, 10);

    // ---- Tunnel 2: two tiles high, blocked by cracked rock: roll into it (hold Shift) ----
    lvl_rect(L, 61, 0, 74, 8, T_SOLID);
    lvl_ground(L, 61, 74, 11);
    lvl_rect(L, 68, 9, 68, 10, T_CRACK);
    lvl_gems(L, 72, 73, 10);

    // ---- Steps up and a drop, with a plank to climb back ----
    lvl_ground(L, 75, 82, 11);
    lvl_put(L, "flag", 76, 10);
    lvl_put(L, "super_egg", 79, 10);    // two players only
    lvl_put(L, "letter", 78, 8);
    lvl_ground(L, 83, 86, 9);
    lvl_ground(L, 87, 90, 7);
    lvl_put(L, "letter", 88, 6);
    lvl_put(L, "bat", 85, 2);
    lvl_ground(L, 91, 100, 11);
    lvl_rect(L, 92, 9, 93, 9, T_ONEWAY);
    lvl_put(L, "letter", 92, 8);
    lvl_rect(L, 95, 10, 96, 10, T_SPIKES);
    lvl_put(L, "letter", 98, 10);
    lvl_put(L, "bat", 97, 2);

    // ---- Tunnel 3: another low crawl ----
    lvl_rect(L, 101, 0, 112, 9, T_SOLID);
    lvl_ground(L, 101, 112, 11);
    lvl_gems(L, 103, 105, 10);

    // ---- The rockfall corridor ----
    lvl_rect(L, 113, 2, 127, 3, T_SOLID);
    lvl_ground(L, 113, 159, 11);
    lvl_put(L, "rockfall", 116, 4);
    lvl_put(L, "letter", 117, 8);
    lvl_put(L, "rockfall", 120, 4);
    lvl_put(L, "rockfall", 124, 4);
    lvl_put(L, "bug", 118, 10);
    lvl_put(L, "letter", 122, 10);
    lvl_put(L, "egg", 125, 10);
    lvl_put(L, "flag", 126, 10);

    // ---- Big Diggs' den: two planks to dodge his roll and his shockwaves ----
    lvl_rect(L, 128, 2, 159, 2, T_SOLID);
    L.arena = [128, 150];
    lvl_rect(L, 133, 8, 136, 8, T_ONEWAY);
    lvl_rect(L, 142, 8, 145, 8, T_ONEWAY);
    lvl_put(L, "bat", 139, 3);
    lvl_put(L, "boss_mole", 146, 10);
    lvl_put(L, "door", 154, 10);
    return L;
}

/// Level 5: deeper in the caverns, where it's dark. Torches on the walls light the way.
/// Tunnels send boulders rolling from right to left (they roll on until they drop into the
/// next pit), mole holes keep sending out little moles and cracks in the roof keep sending
/// out bats. No mushrooms down here. Hissandra the cobra waits at the end.
/// Reach: every step is within a jump (4 tiles; ledges here are at most 3 up), every pit is
/// 3 wide with the same floor height on both sides, and the low tunnel has floor on both ends.
function level_shadowrock()
{
    var L = lvl_create("SHADOWROCK HOLLOW", 172, 15, "", make_colour_rgb(12, 5, 4), make_colour_rgb(84, 36, 14));
    L.tileset = ts_cave;
    L.bg = [spr_bg_cave_far, spr_bg_cave_top, spr_bg_cave_near];
    L.bg_tint = make_colour_rgb(140, 100, 90);
    L.cloud_drift = 0;
    L.deco = "cave";
    L.vine_odds = 1;
    L.mushrooms = false;
    L.dark = 0.6;

    // The cave roof over the whole level (rows 0-1).
    lvl_rect(L, 0, 0, 171, 1, T_SOLID);

    // ---- The way in. Behind the start, in the rock wall at the level's left end: speed
    //      blocks, and behind them a den with a super gem. Only a snake flung by SNUG-ATTACK
    //      from the floor here (well away from the moles, bats and boulders) smashes in. ----
    lvl_ground(L, 0, 21, 11);
    lvl_rect(L, 0, 2, 4, 10, T_SOLID);
    lvl_rect(L, 1, 9, 3, 10, T_EMPTY);
    lvl_rect(L, 4, 9, 4, 10, T_SPEED);
    lvl_put(L, "super_gem", 2, 10);
    lvl_put(L, "gem", 1, 10);
    lvl_put(L, "gem", 3, 10);
    lvl_combo(L, "snug", 15, 10, -1, "gem", [1, 3, 11]);
    lvl_put(L, "start", 7, 10);
    lvl_put(L, "torch", 6, 7);
    lvl_gems(L, 6, 9, 9);
    lvl_put(L, "torch", 11, 7);
    lvl_put(L, "letter", 12, 10);
    lvl_put(L, "torch", 19, 7);

    // ---- Boulder run 1: they roll out of the tunnel at 45 and drop into the pit at 22-24.
    //      Two planks overhead to wait on while one rolls by. ----
    lvl_ground(L, 25, 64, 11);
    lvl_put(L, "torch", 27, 6);
    lvl_rect(L, 30, 8, 33, 8, T_ONEWAY);
    lvl_put(L, "letter", 31, 7);
    lvl_put(L, "bat_crack", 35, 2);
    lvl_rect(L, 38, 8, 41, 8, T_ONEWAY);
    lvl_put(L, "gem", 39, 7);
    lvl_put(L, "gem", 40, 7);
    lvl_put(L, "letter", 41, 7);
    lvl_put(L, "torch", 43, 6);
    lvl_put(L, "boulders", 45, 10);

    // ---- The mole field: two holes and a rock to hop over ----
    lvl_put(L, "torch", 49, 6);
    lvl_put(L, "mole_hole", 51, 10);
    lvl_rect(L, 54, 9, 56, 10, T_SOLID);
    lvl_put(L, "letter", 55, 8);
    lvl_put(L, "mole_hole", 59, 10);
    lvl_put(L, "torch", 58, 6);
    lvl_put(L, "flag", 62, 10);
    lvl_put(L, "super_egg", 63, 10);    // two players only

    // ---- Boulder run 2: out of the tunnel at 95, along the high floor, off the step at 80
    //      and on into the pit at 65-67 ----
    lvl_ground(L, 68, 79, 11);
    lvl_put(L, "torch", 70, 7);
    lvl_put(L, "egg", 71, 10);
    lvl_put(L, "letter", 74, 10);
    lvl_put(L, "bat_crack", 76, 2);
    lvl_ground(L, 80, 108, 9);
    lvl_rect(L, 84, 6, 87, 6, T_ONEWAY);
    lvl_put(L, "letter", 85, 5);
    lvl_put(L, "letter", 87, 5);
    lvl_put(L, "torch", 89, 4);
    lvl_put(L, "bat_crack", 91, 2);
    lvl_put(L, "torch", 93, 5);
    lvl_put(L, "boulders", 95, 8);

    // ---- A low crawl through the rock (one tile high), lit only by the snake ----
    lvl_rect(L, 98, 0, 107, 7, T_SOLID);
    lvl_gems(L, 99, 101, 8);
    lvl_gems(L, 105, 106, 8);

    // ---- Boulder run 3: out of the tunnel at 128, into the pit at 112-114, over thorns ----
    lvl_ground(L, 109, 111, 11);        // two tiles down from the crawl: a jump back up
    lvl_ground(L, 115, 171, 11);
    lvl_put(L, "torch", 110, 7);
    lvl_put(L, "letter", 110, 8);
    lvl_put(L, "letter", 117, 10);
    lvl_rect(L, 120, 10, 121, 10, T_SPIKES);
    lvl_put(L, "bat_crack", 121, 2);
    lvl_put(L, "mole_hole", 124, 10);
    lvl_put(L, "torch", 123, 6);
    lvl_put(L, "letter", 126, 10);
    lvl_put(L, "boulders", 128, 10);
    lvl_put(L, "flag", 131, 10);
    lvl_put(L, "egg", 132, 10);

    // ---- Hissandra's lair: open floor, no planks (from a plank she was too easy to tongue) ----
    L.arena = [134, 162];
    lvl_put(L, "torch", 136, 5);
    lvl_put(L, "torch", 145, 5);
    lvl_put(L, "torch", 154, 5);
    lvl_put(L, "boss_cobra", 157, 10);
    lvl_put(L, "torch", 163, 6);
    lvl_put(L, "door", 167, 10);
    lvl_put(L, "torch", 170, 7);
    return L;
}

/// Level 6: the last stage of the caverns, an ancient bone pit. Dim again, purple-brown.
/// Little skeletons with swords and skeleton birds: only a boost breaks them (jump over
/// them or boost into them). Loose rocks in the roof, a low crawl, and at the bottom
/// Rex Bonejaw, the dinosaur skeleton, who can only be beaten with boosts too.
/// Reach: every step is 2 tiles, planks at most 3 above their floor, pits 3 wide with the same
/// floor height on both sides. No skeleton waits in the crawl (Peto can't boost in there).
function level_bonepit()
{
    var L = lvl_create("BONEYARD DEPTHS", 182, 15, "", make_colour_rgb(16, 6, 18), make_colour_rgb(70, 34, 60));
    L.tileset = ts_bone;
    L.bg = [spr_bg_cave_far, spr_bg_cave_top, spr_bg_cave_near];
    L.bg_tint = make_colour_rgb(150, 105, 150);
    L.cloud_drift = 0;
    L.deco = "bone";
    L.vine_odds = 1;
    L.mushrooms = false;
    L.dark = 0.55;
    L.dark_col = make_colour_rgb(26, 6, 30);

    // The cave roof over the whole level (rows 0-1).
    lvl_rect(L, 0, 0, 181, 1, T_SOLID);

    // ---- The way down: the first skeleton ----
    lvl_ground(L, 0, 20, 11);
    lvl_put(L, "start", 3, 10);
    lvl_put(L, "torch", 2, 7);
    lvl_gems(L, 6, 9, 9);
    lvl_put(L, "torch", 11, 7);
    lvl_put(L, "letter", 12, 10);
    lvl_put(L, "skel", 17, 10);
    lvl_put(L, "torch", 19, 7);

    // ---- A pit, a plank and the first skeleton bird ----
    lvl_ground(L, 24, 40, 11);
    lvl_rect(L, 28, 8, 31, 8, T_ONEWAY);
    lvl_put(L, "letter", 29, 7);
    lvl_gems(L, 30, 31, 7);
    lvl_put(L, "bonebird", 33, 4);
    lvl_put(L, "torch", 35, 6);
    lvl_put(L, "skel", 37, 10);

    // ---- Up onto a long ledge: skeletons on patrol, rocks in the roof ----
    lvl_ground(L, 41, 60, 9);
    lvl_put(L, "letter", 43, 8);
    lvl_put(L, "rockfall", 47, 2);
    lvl_put(L, "skel", 50, 8);
    lvl_put(L, "torch", 52, 5);
    lvl_put(L, "bonebird", 54, 3);
    lvl_gems(L, 54, 56, 6);
    lvl_put(L, "letter", 55, 8);
    lvl_put(L, "flag", 58, 8);
    lvl_put(L, "super_egg", 59, 8);     // two players only

    // ---- Down two, then a low crawl through the bones (one tile high) ----
    lvl_ground(L, 61, 75, 11);
    lvl_put(L, "torch", 62, 7);
    lvl_rect(L, 64, 0, 72, 9, T_SOLID);
    lvl_gems(L, 65, 67, 10);
    lvl_gems(L, 69, 71, 10);
    lvl_put(L, "torch", 74, 7);

    // ---- The ossuary: a pit, planks to hide on, skeletons and birds ----
    lvl_ground(L, 76, 79, 11);
    lvl_ground(L, 83, 100, 11);
    lvl_put(L, "bonebird", 81, 4);
    lvl_put(L, "letter", 78, 8);
    lvl_put(L, "skel", 86, 10);
    lvl_put(L, "letter", 85, 10);
    lvl_rect(L, 89, 8, 92, 8, T_ONEWAY);
    lvl_put(L, "letter", 90, 7);
    lvl_put(L, "torch", 88, 5);
    lvl_put(L, "skel", 95, 10);
    lvl_put(L, "bonebird", 96, 4);
    lvl_put(L, "egg", 98, 10);
    lvl_put(L, "torch", 99, 6);

    // ---- Steps up to a skeleton's lookout and down again ----
    lvl_ground(L, 101, 106, 9);
    lvl_ground(L, 107, 112, 7);
    lvl_put(L, "skel", 110, 6);
    lvl_put(L, "letter", 109, 6);
    lvl_put(L, "torch", 106, 4);
    lvl_ground(L, 113, 120, 9);
    lvl_rect(L, 114, 6, 116, 6, T_ONEWAY);
    lvl_put(L, "letter", 115, 5);
    lvl_gems(L, 117, 119, 8);

    // ---- The rockfall gallery ----
    lvl_ground(L, 121, 181, 11);
    lvl_put(L, "rockfall", 124, 2);
    lvl_put(L, "bonebird", 126, 4);
    lvl_put(L, "letter", 127, 10);
    lvl_put(L, "rockfall", 129, 2);
    lvl_put(L, "skel", 131, 10);
    lvl_put(L, "torch", 132, 6);
    lvl_put(L, "flag", 135, 10);
    lvl_put(L, "egg", 136, 10);

    // ---- Rex Bonejaw's den: two planks, out of reach of his tail ----
    L.arena = [139, 170];
    lvl_put(L, "torch", 140, 5);
    lvl_rect(L, 144, 8, 147, 8, T_ONEWAY);
    lvl_put(L, "torch", 151, 5);
    lvl_rect(L, 157, 8, 160, 8, T_ONEWAY);
    lvl_put(L, "torch", 162, 5);
    lvl_put(L, "boss_dino", 164, 10);
    lvl_put(L, "torch", 171, 6);
    lvl_put(L, "door", 176, 10);
    lvl_put(L, "torch", 180, 7);
    return L;
}

/// Level 10: down under the sea where the pirate ship sank, a sunken grotto of sand, rocks and water. Lakes to swim
/// across (snakes float and can jump out of the water), currents that drag the snakes along
/// (a friendly one across the first lake, a water spout up to a high ledge, a flooded tunnel
/// that sweeps you through; and a dangerous one pulling towards a waterfall), jumping
/// piranhas, and Baron Clawbucks the giant crab at the end.
/// Reach: steps are 2 tiles, letters at most 3 above a floor or the water surface, log gaps
/// at most 3 wide; the high ledge is reached by the spout, and left again by steps (and back).
/// No letters in the flooded tunnel or the crab's arena.
function level_grotto()
{
    var L = lvl_create("SUNKEN GROTTO", 190, 15, "", make_colour_rgb(4, 20, 30), make_colour_rgb(30, 92, 112));
    L.tileset = ts_sand;
    L.bg = [spr_bg_cave_far, spr_bg_cave_top, spr_bg_cave_near];
    L.bg_tint = make_colour_rgb(110, 170, 185);
    L.cloud_drift = 0;
    L.deco = "sea";
    L.vine_odds = 1;
    L.mushrooms = false;
    L.dark = 0.3;
    L.dark_col = make_colour_rgb(2, 16, 26);

    // The cave roof over the whole level (rows 0-1).
    lvl_rect(L, 0, 0, 189, 1, T_SOLID);

    // ---- The shore ----
    lvl_ground(L, 0, 24, 11);
    lvl_put(L, "start", 3, 10);
    lvl_put(L, "torch", 2, 7);
    lvl_gems(L, 6, 9, 9);
    lvl_put(L, "letter", 12, 8);
    lvl_put(L, "torch", 14, 7);
    lvl_rect(L, 18, 9, 19, 10, T_SOLID);
    lvl_put(L, "bat_crack", 21, 2);
    lvl_put(L, "letter", 22, 8);

    // ---- Lake 1: a gentle current carries you across; piranhas below ----
    lvl_ground(L, 25, 40, 13);
    lvl_water(L, 25, 11, 40, 12);
    lvl_current(L, 25, 11, 40, 12, 1.3, 0);
    lvl_put(L, "piranha", 29, 11);
    lvl_put(L, "letter", 33, 8);
    lvl_put(L, "piranha", 36, 11);

    // ---- Sand and rocks, then a pool with a water spout up the cliff ----
    lvl_ground(L, 41, 56, 11);
    lvl_put(L, "torch", 43, 7);
    lvl_gems(L, 45, 47, 9);
    lvl_put(L, "letter", 47, 8);
    lvl_put(L, "bat_crack", 50, 2);
    lvl_rect(L, 52, 9, 53, 10, T_SOLID);
    lvl_ground(L, 57, 60, 13);
    lvl_water(L, 57, 11, 60, 12);
    lvl_current(L, 58, 2, 59, 12, 0, -6.5);   // the spout lifts you up past the ledge
    lvl_put(L, "torch", 56, 7);

    // ---- The high ledge, and steps down its far side (and back up) ----
    lvl_ground(L, 61, 75, 5);
    lvl_put(L, "torch", 64, 2);
    lvl_put(L, "letter", 68, 3);
    lvl_gems(L, 70, 72, 3);
    lvl_ground(L, 76, 78, 7);
    lvl_ground(L, 79, 81, 9);
    lvl_put(L, "letter", 80, 6);
    lvl_ground(L, 82, 86, 11);
    lvl_put(L, "flag", 84, 10);
    lvl_put(L, "super_egg", 85, 10);    // two players only

    // ---- Lake 2, the falls: a strong current drags you under the floating logs and on to
    //      the waterfall. Hop from log to log (gaps 2-3 wide); in the water, swim hard or jump. ----
    lvl_ground(L, 87, 103, 13);
    lvl_water(L, 87, 11, 103, 12);
    lvl_current(L, 87, 11, 103, 12, 1.8, 0);
    lvl_rect(L, 89, 10, 90, 10, T_ONEWAY);
    lvl_rect(L, 93, 10, 94, 10, T_ONEWAY);
    lvl_rect(L, 97, 10, 98, 10, T_ONEWAY);
    lvl_rect(L, 101, 10, 102, 10, T_ONEWAY);
    lvl_put(L, "piranha", 92, 11);
    lvl_put(L, "letter", 98, 6);
    lvl_put(L, "piranha", 100, 11);
    lvl_put(L, "torch", 96, 6);
    lvl_current(L, 104, 11, 105, 14, 0, 5);   // the waterfall into the pit

    // ---- Sand, then a flooded tunnel: no air, and a current sweeps you through ----
    lvl_ground(L, 106, 114, 11);
    lvl_put(L, "torch", 107, 7);
    lvl_rect(L, 109, 9, 110, 10, T_SOLID);
    lvl_put(L, "letter", 112, 8);
    lvl_rect(L, 115, 0, 126, 9, T_SOLID);
    lvl_ground(L, 115, 126, 13);
    lvl_water(L, 115, 10, 126, 12);
    lvl_current(L, 115, 10, 126, 12, 2.2, 0);
    lvl_gems(L, 117, 124, 10);

    // ---- A piranha pool under a plank, and the beach ----
    lvl_ground(L, 127, 130, 11);
    lvl_ground(L, 131, 134, 13);
    lvl_water(L, 131, 11, 134, 12);
    lvl_rect(L, 130, 8, 135, 8, T_ONEWAY);
    lvl_put(L, "letter", 132, 6);
    lvl_put(L, "piranha", 133, 11);
    lvl_ground(L, 135, 189, 11);
    lvl_put(L, "torch", 128, 7);
    lvl_put(L, "letter", 137, 8);
    lvl_put(L, "flag", 139, 10);
    lvl_put(L, "egg", 140, 10);
    lvl_put(L, "bat_crack", 140, 2);

    // ---- Baron Clawbucks' beach: two planks to get above his claws and banknotes ----
    L.arena = [143, 175];
    lvl_put(L, "torch", 145, 5);
    lvl_rect(L, 149, 8, 152, 8, T_ONEWAY);
    lvl_put(L, "torch", 158, 5);
    lvl_rect(L, 164, 8, 167, 8, T_ONEWAY);
    lvl_put(L, "torch", 171, 5);
    lvl_put(L, "boss_crab", 170, 10);
    lvl_put(L, "torch", 178, 6);
    lvl_put(L, "door", 184, 10);
    lvl_put(L, "torch", 187, 7);
    return L;
}

/// Level 11: the deep. Completely under water: the snakes swim anywhere (Jump/Up swims up,
/// Down dives). Reefs, a channel with a current against you, a vent that lifts you to a high
/// shelf, a down-current over a bed of sea urchins, a jellyfish forest with a fast lane
/// along the top, a reef maze, and at the end Queen Voltella guarding a huge sunken ship
/// (only its bow shows here; level 9 is inside it). The way in is the hole in its hull.
/// Reach: everything is open water, so every place can be swum to; passages are 3+ tiles
/// tall and no letter sits in one, or in the queen's arena.
function level_deep()
{
    var L = lvl_create("THE DEEP", 200, 20, "", make_colour_rgb(2, 10, 30), make_colour_rgb(10, 50, 90));
    L.tileset = ts_sand;
    L.bg = [spr_bg_cave_far, spr_bg_cave_top, spr_bg_cave_near];
    L.bg_tint = make_colour_rgb(70, 120, 170);
    L.cloud_drift = 0;
    L.deco = "sea";
    L.vine_odds = 2;
    L.mushrooms = false;
    L.dark = 0.45;
    L.dark_col = make_colour_rgb(0, 8, 26);
    L.swim = "free";

    // Rock above, water everywhere below it.
    lvl_rect(L, 0, 0, 199, 1, T_SOLID);
    lvl_water(L, 0, 2, 199, 19);

    // ---- The sea floor where you start ----
    lvl_ground(L, 0, 24, 16);
    lvl_put(L, "start", 3, 15);
    lvl_put(L, "anemone", 2, 15);
    lvl_gems(L, 6, 10, 12);
    lvl_put(L, "letter", 12, 10);
    lvl_put(L, "anemone", 14, 15);
    lvl_put(L, "piranha", 19, 9);
    lvl_rect(L, 21, 11, 22, 15, T_SOLID);

    // ---- Under the reef: a channel with a current pushing against you ----
    lvl_ground(L, 25, 50, 17);
    lvl_rect(L, 30, 2, 44, 8, T_SOLID);
    lvl_current(L, 28, 9, 46, 16, -1.3, 0);
    lvl_put(L, "anemone", 27, 16);
    lvl_gems(L, 31, 33, 14);
    lvl_put(L, "octopus", 34, 14);
    lvl_put(L, "letter", 37, 12);
    lvl_put(L, "jelly", 40, 11);
    lvl_put(L, "anemone", 47, 16);

    // ---- A vent lifts you to a high shelf; beyond it, a down-current over sea urchins ----
    lvl_ground(L, 51, 75, 18);
    lvl_put(L, "anemone", 52, 17);
    lvl_current(L, 54, 4, 55, 17, 0, -3.5);
    lvl_rect(L, 58, 5, 67, 6, T_SOLID);
    lvl_put(L, "letter", 62, 4);
    lvl_put(L, "octopus", 66, 3);
    lvl_rect(L, 60, 17, 66, 17, T_SPIKES);
    lvl_current(L, 60, 8, 66, 16, 0, 2.2);
    lvl_put(L, "jelly", 63, 11);
    lvl_put(L, "piranha", 70, 8);
    lvl_put(L, "letter", 72, 10);
    lvl_put(L, "jelly", 70, 14);
    lvl_put(L, "anemone", 73, 17);

    // ---- The jellyfish forest, with a fast lane along the top ----
    lvl_ground(L, 76, 100, 17);
    lvl_put(L, "flag", 77, 16);
    lvl_put(L, "super_egg", 78, 16);    // two players only
    lvl_current(L, 78, 3, 99, 6, 1.8, 0);
    lvl_gems(L, 85, 95, 4);
    lvl_put(L, "jelly", 80, 8);
    lvl_put(L, "anemone", 82, 16);
    lvl_put(L, "jelly", 84, 13);
    lvl_put(L, "jelly", 88, 9);
    lvl_put(L, "letter", 90, 15);
    lvl_put(L, "jelly", 92, 12);
    lvl_put(L, "anemone", 94, 16);
    lvl_put(L, "jelly", 96, 8);

    // ---- The reef maze: through a gap low, over a wall, under a wall ----
    lvl_ground(L, 101, 125, 18);
    lvl_rect(L, 104, 2, 107, 9, T_SOLID);
    lvl_rect(L, 104, 13, 107, 17, T_SOLID);
    lvl_put(L, "anemone", 109, 17);
    lvl_put(L, "letter", 110, 6);
    lvl_put(L, "piranha", 110, 12);
    lvl_rect(L, 113, 6, 116, 17, T_SOLID);
    lvl_put(L, "piranha", 118, 9);
    lvl_put(L, "letter", 118, 14);
    lvl_put(L, "anemone", 118, 17);
    lvl_rect(L, 120, 2, 123, 11, T_SOLID);
    lvl_put(L, "anemone", 124, 17);

    // ---- Open water before the wreck: a current helps you along the bottom ----
    lvl_ground(L, 126, 149, 16);
    lvl_current(L, 126, 11, 148, 15, 1.4, 0);
    lvl_put(L, "letter", 128, 9);
    lvl_put(L, "anemone", 129, 15);
    lvl_put(L, "piranha", 131, 6);
    lvl_put(L, "octopus", 133, 13);
    lvl_put(L, "jelly", 136, 8);
    lvl_put(L, "letter", 138, 5);
    lvl_put(L, "octopus", 141, 12);
    lvl_put(L, "anemone", 143, 15);
    lvl_put(L, "jelly", 145, 6);
    lvl_put(L, "letter", 146, 10);
    lvl_put(L, "flag", 147, 15);
    lvl_put(L, "egg", 148, 15);

    // ---- Queen Voltella's water, in front of the sunken ship ----
    lvl_ground(L, 150, 199, 17);
    L.arena = [151, 180];
    lvl_put(L, "anemone", 153, 16);
    lvl_rect(L, 156, 15, 157, 16, T_SOLID);
    lvl_put(L, "anemone", 163, 16);
    lvl_put(L, "boss_jelly", 168, 9);
    lvl_put(L, "anemone", 171, 16);
    lvl_rect(L, 174, 15, 175, 16, T_SOLID);
    lvl_put(L, "anemone", 179, 16);
    // The bow of the huge wreck; its hull runs on past the end of the level.
    lvl_put(L, "wreck", 181, 16);
    lvl_put(L, "door", 190, 16);
    return L;
}

/// Level 12: inside the sunken ship (the one that sank off Sunset Shore). Dry decks lit by lanterns, with pirate skeletons that
/// leap at you (only a boost breaks them), and flooded holds full of piranhas, jellyfish and
/// octopuses: swim freely under water, jump out at the surface. A hold to cross on planks (or
/// by swimming), a flooded corridor with no air, a bulkhead to dive under, and at the end
/// Captain Octavius the octopus pirate in his cabin.
/// Reach: deck steps are 2 tiles, plank gaps at most 3, every pool's surface is level with its
/// banks so you can jump out; no letter in the captain's cabin.
function level_wreck()
{
    var L = lvl_create("THE SUNKEN GALLEON", 190, 22, "", make_colour_rgb(20, 10, 4), make_colour_rgb(70, 40, 20));
    L.tileset = ts_ship;
    L.bg = [spr_bg_ship_far, spr_bg_ship_top, spr_bg_ship_near];
    L.bg_tint = make_colour_rgb(170, 130, 100);
    L.cloud_drift = 0;
    L.deco = "ship";
    L.vine_odds = 2;
    L.mushrooms = false;
    L.dark = 0.5;
    L.dark_col = make_colour_rgb(14, 6, 2);
    L.swim = "free";

    // The deck above (rows 0-1).
    lvl_rect(L, 0, 0, 189, 1, T_SOLID);

    // ---- The way in: a dry hold ----
    lvl_ground(L, 0, 20, 14);
    lvl_put(L, "start", 3, 13);
    lvl_put(L, "lantern", 2, 2);
    lvl_gems(L, 5, 8, 11);
    lvl_rect(L, 9, 12, 10, 13, T_SOLID);
    lvl_put(L, "letter", 11, 9);
    lvl_put(L, "lantern", 12, 2);
    lvl_put(L, "pirate", 16, 13);

    // ---- Flooded hold 1: hop across on the planks, or swim (piranhas, a jellyfish) ----
    lvl_ground(L, 21, 42, 21);
    lvl_water(L, 21, 14, 42, 20);
    lvl_rect(L, 23, 12, 25, 12, T_ONEWAY);
    lvl_rect(L, 29, 11, 31, 11, T_ONEWAY);
    lvl_rect(L, 35, 12, 37, 12, T_ONEWAY);
    lvl_rect(L, 40, 13, 41, 13, T_ONEWAY);
    lvl_put(L, "lantern", 27, 2);
    lvl_put(L, "lantern", 38, 2);
    lvl_gems(L, 24, 27, 18);
    lvl_put(L, "piranha", 26, 17);
    lvl_put(L, "jelly", 31, 16);
    lvl_put(L, "letter", 31, 19);
    lvl_put(L, "letter", 36, 10);
    lvl_put(L, "piranha", 37, 19);
    lvl_put(L, "octopus", 40, 18);

    // ---- A dry deck with cargo and pirates ----
    lvl_ground(L, 43, 64, 14);
    lvl_put(L, "lantern", 46, 2);
    lvl_rect(L, 48, 12, 49, 13, T_SOLID);
    lvl_rect(L, 50, 10, 51, 13, T_SOLID);
    lvl_put(L, "letter", 51, 7);
    lvl_put(L, "pirate", 54, 13);
    lvl_put(L, "lantern", 57, 2);
    lvl_put(L, "letter", 58, 10);
    lvl_put(L, "pirate", 60, 13);
    lvl_put(L, "flag", 62, 13);
    lvl_put(L, "super_egg", 63, 13);    // two players only

    // ---- A flooded corridor: water right up to the beams, a current helps you through ----
    lvl_rect(L, 65, 2, 90, 10, T_SOLID);
    lvl_ground(L, 65, 90, 21);
    lvl_water(L, 65, 11, 90, 20);
    lvl_current(L, 67, 11, 88, 20, 1.3, 0);
    lvl_gems(L, 68, 72, 12);
    lvl_put(L, "jelly", 70, 14);
    lvl_put(L, "piranha", 75, 12);
    lvl_put(L, "letter", 77, 16);
    lvl_put(L, "jelly", 79, 18);
    lvl_put(L, "octopus", 84, 13);
    lvl_put(L, "piranha", 86, 19);

    // ---- Decks up and down, pirates on the upper deck ----
    lvl_ground(L, 91, 96, 14);
    lvl_put(L, "letter", 95, 10);
    lvl_ground(L, 97, 102, 12);
    lvl_put(L, "lantern", 99, 2);
    lvl_put(L, "pirate", 100, 11);
    lvl_ground(L, 103, 108, 10);
    lvl_put(L, "letter", 105, 7);
    lvl_put(L, "pirate", 106, 9);
    lvl_ground(L, 109, 110, 12);
    lvl_ground(L, 111, 115, 14);
    lvl_put(L, "lantern", 112, 2);

    // ---- Flooded hold 2: a bulkhead to dive under ----
    lvl_ground(L, 116, 138, 21);
    lvl_water(L, 116, 14, 138, 20);
    lvl_rect(L, 126, 2, 127, 16, T_SOLID);
    lvl_put(L, "lantern", 120, 2);
    lvl_gems(L, 118, 120, 18);
    lvl_put(L, "piranha", 121, 17);
    lvl_put(L, "jelly", 130, 18);
    lvl_put(L, "letter", 131, 15);
    lvl_put(L, "piranha", 133, 16);
    lvl_put(L, "octopus", 136, 18);
    lvl_put(L, "lantern", 133, 2);

    // ---- The last dry deck before the captain's cabin ----
    lvl_ground(L, 139, 152, 14);
    lvl_put(L, "lantern", 142, 2);
    lvl_put(L, "pirate", 144, 13);
    lvl_put(L, "letter", 147, 10);
    lvl_put(L, "lantern", 149, 2);
    lvl_put(L, "flag", 150, 13);
    lvl_put(L, "egg", 151, 13);

    // ---- Captain Octavius' cabin: two planks to get above his low sweep ----
    lvl_ground(L, 153, 189, 14);
    L.arena = [154, 180];
    lvl_put(L, "lantern", 157, 2);
    lvl_rect(L, 159, 11, 162, 11, T_ONEWAY);
    lvl_put(L, "lantern", 166, 2);
    lvl_rect(L, 172, 11, 175, 11, T_ONEWAY);
    lvl_put(L, "boss_octo", 170, 13);
    lvl_put(L, "lantern", 177, 2);
    lvl_put(L, "door", 185, 13);
    lvl_put(L, "lantern", 186, 2);
    return L;
}

/// Level 7: up from the caverns and out onto a sunny Caribbean beach. Giant oysters on the sand
/// (shut, only a boost breaks them; open, any attack does), giant mosquitoes that dive at you,
/// two lagoons to swim, and people relaxing under umbrellas: bounce on an umbrella to reach the
/// high boardwalks (it folds onto its owner's head, and opens again a while later). At the end
/// the Stinging Hive hangs from a leaning palm. From this level on there are only 5 wrong
/// guesses instead of 6.
/// Reach: the high boardwalks (8 tiles up) are right above an umbrella, which throws a snake
/// about 9.5 tiles up; every step is 2 tiles; each lagoon's surface is level with a bank; letters
/// are at most 3 above a floor or the water; none in the hive's arena.
function level_beach()
{
    var L = lvl_create("CORAL COVE", 192, 16, "", make_colour_rgb(30, 110, 220), make_colour_rgb(160, 220, 250));
    L.tileset = ts_beach;
    L.bg = [spr_bg_beach_far, spr_bg_clouds, spr_bg_beach_near];
    L.deco = "beach";
    L.vine_odds = 100000;
    L.mushrooms = false;

    // ---- The beach: an oyster, a sunbather and the first boardwalk ----
    lvl_ground(L, 0, 30, 13);
    lvl_put(L, "start", 3, 12);
    lvl_put(L, "palm", 1, 12);
    lvl_gems(L, 6, 9, 11);
    lvl_put(L, "letter", 10, 10);
    lvl_put(L, "oyster", 14, 12);
    lvl_put(L, "umbrella", 20, 12);
    lvl_rect(L, 18, 5, 25, 5, T_ONEWAY);
    lvl_gems(L, 19, 21, 4);
    lvl_put(L, "letter", 23, 4);
    lvl_put(L, "palm", 26, 12);
    lvl_put(L, "mosquito", 28, 8);

    // ---- Lagoon 1: swim across (its surface is level with both banks) ----
    lvl_ground(L, 31, 42, 15);
    lvl_water(L, 31, 13, 42, 14);
    lvl_put(L, "letter", 36, 10);
    lvl_put(L, "mosquito", 39, 8);

    // ---- More beach: oysters, a sunbather, a long boardwalk up high ----
    lvl_ground(L, 43, 70, 13);
    lvl_put(L, "oyster", 47, 12);
    lvl_put(L, "umbrella", 52, 12);
    lvl_rect(L, 49, 5, 56, 5, T_ONEWAY);
    lvl_put(L, "letter", 54, 4);
    lvl_rect(L, 59, 6, 63, 6, T_ONEWAY);
    lvl_gems(L, 60, 62, 5);
    lvl_rect(L, 66, 5, 70, 5, T_ONEWAY);
    lvl_put(L, "letter", 60, 10);
    lvl_put(L, "palm", 57, 12);
    lvl_put(L, "mosquito", 64, 9);
    lvl_put(L, "oyster", 67, 12);

    // ---- The dunes: two steps up and down again ----
    lvl_ground(L, 71, 76, 11);
    lvl_ground(L, 77, 82, 9);
    lvl_put(L, "letter", 79, 6);
    lvl_put(L, "mosquito", 80, 4);
    lvl_ground(L, 83, 88, 11);
    lvl_put(L, "oyster", 85, 10);
    lvl_put(L, "flag", 87, 10);
    lvl_put(L, "super_egg", 88, 10);    // two players only
    lvl_ground(L, 89, 90, 13);

    // ---- Lagoon 2: wide, with floating logs; mosquitoes over the water ----
    lvl_ground(L, 91, 108, 15);
    lvl_water(L, 91, 13, 108, 14);
    lvl_rect(L, 94, 10, 95, 10, T_ONEWAY);
    lvl_rect(L, 99, 10, 100, 10, T_ONEWAY);
    lvl_rect(L, 104, 10, 105, 10, T_ONEWAY);
    lvl_put(L, "letter", 99, 9);
    lvl_gems(L, 103, 106, 12);
    lvl_put(L, "mosquito", 97, 6);
    lvl_put(L, "mosquito", 103, 6);

    // ---- A busy stretch of beach: two sunbathers and high boardwalks above them ----
    lvl_ground(L, 109, 150, 13);
    lvl_put(L, "palm", 110, 12);
    lvl_put(L, "umbrella", 113, 12);
    lvl_rect(L, 111, 5, 119, 5, T_ONEWAY);
    lvl_put(L, "letter", 117, 4);
    lvl_put(L, "oyster", 118, 12);
    lvl_put(L, "letter", 121, 10);
    lvl_put(L, "umbrella", 125, 12);
    lvl_rect(L, 123, 5, 131, 5, T_ONEWAY);
    lvl_gems(L, 124, 127, 4);
    lvl_put(L, "letter", 129, 4);
    lvl_put(L, "oyster", 128, 12);
    lvl_put(L, "mosquito", 134, 9);
    lvl_put(L, "palm", 137, 12);
    lvl_put(L, "flag", 140, 12);
    lvl_put(L, "egg", 141, 12);
    lvl_put(L, "letter", 145, 10);
    lvl_put(L, "mosquito", 147, 8);

    // ---- The Stinging Hive's beach: it swings from a leaning palm. Two umbrellas under its
    // swing throw you up above it; a plank at each side to lash it from. ----
    lvl_ground(L, 151, 191, 13);
    L.arena = [152, 178];
    lvl_rect(L, 155, 10, 157, 10, T_ONEWAY);
    lvl_rect(L, 173, 10, 175, 10, T_ONEWAY);
    lvl_put(L, "umbrella", 161, 12);
    lvl_put(L, "umbrella", 169, 12);
    lvl_put(L, "boss_hive", 165, 12);
    lvl_put(L, "door", 186, 12);
    lvl_put(L, "palm", 189, 12);
    return L;
}

/// Level 8: further along the beach, where coastal rocks rise out of the sand: climb up over
/// them and back down to the sand. Pirates hide in the bushes and leap out at you (living
/// ones: the tongue, a stomp or a boost beats them), giant mosquitoes buzz about, sunbathers'
/// umbrellas bounce you up to the boardwalks, and a tide pool lies between the rocks. At the
/// end Count Skeeterfang, a huge mad mosquito with a missile launcher on its tail.
/// Reach: rock steps are 2 tiles; boardwalks (8 up) sit right above an umbrella; the tide
/// pool's surface is level with its rock banks; letters at most 3 above a floor or the water;
/// none in the boss's arena.
function level_bay()
{
    var L = lvl_create("BUCCANEER BAY", 200, 16, "", make_colour_rgb(40, 120, 220), make_colour_rgb(170, 225, 250));
    L.tileset = ts_beach2;
    L.bg = [spr_bg_beach_far, spr_bg_clouds, spr_bg_beach_near];
    L.deco = "beach";
    L.vine_odds = 100000;
    L.mushrooms = false;

    // ---- The sand, and the first pirate in a bush ----
    lvl_ground(L, 0, 18, 13);
    lvl_put(L, "start", 3, 12);
    lvl_put(L, "palm", 1, 12);
    lvl_gems(L, 5, 7, 11);
    lvl_put(L, "letter", 8, 10);
    lvl_put(L, "bushpirate", 14, 12);

    // ---- Rocks: up two at a time to a flat top, and down again ----
    lvl_rock(L, 19, 11, 22, 15);
    lvl_rock(L, 23, 9, 26, 15);
    lvl_rock(L, 27, 7, 31, 15);
    lvl_rock(L, 32, 9, 34, 15);
    lvl_rock(L, 35, 11, 36, 15);
    lvl_put(L, "letter", 29, 4);
    lvl_gems(L, 27, 28, 6);
    lvl_put(L, "mosquito", 25, 4);

    // ---- Sand: a sunbather with a boardwalk above, a pirate further on ----
    lvl_ground(L, 37, 58, 13);
    lvl_put(L, "umbrella", 43, 12);
    lvl_rect(L, 40, 5, 47, 5, T_ONEWAY);
    lvl_put(L, "letter", 44, 4);
    lvl_gems(L, 41, 42, 4);
    lvl_put(L, "bushpirate", 50, 12);
    lvl_put(L, "letter", 54, 10);
    lvl_put(L, "mosquito", 56, 8);

    // ---- A tide pool between two rocks ----
    lvl_rock(L, 57, 11, 58, 15);
    lvl_rock(L, 59, 10, 61, 15);
    lvl_ground(L, 62, 68, 14);
    lvl_water(L, 62, 10, 68, 13);
    lvl_rock(L, 69, 10, 72, 15);
    lvl_rock(L, 73, 12, 74, 15);
    lvl_put(L, "letter", 65, 7);
    lvl_put(L, "mosquito", 66, 4);

    // ---- Sand: a checkpoint, two pirates, a sunbather and a boardwalk ----
    lvl_ground(L, 75, 100, 13);
    lvl_put(L, "flag", 77, 12);
    lvl_put(L, "super_egg", 78, 12);    // two players only
    lvl_put(L, "letter", 80, 10);
    lvl_put(L, "bushpirate", 84, 12);
    lvl_put(L, "umbrella", 90, 12);
    lvl_rect(L, 87, 5, 94, 5, T_ONEWAY);
    lvl_put(L, "letter", 91, 4);
    lvl_gems(L, 88, 89, 4);
    lvl_put(L, "bushpirate", 96, 12);
    lvl_put(L, "palm", 99, 12);

    // ---- A big rock with a pirate hiding up on top ----
    lvl_rock(L, 101, 11, 103, 15);
    lvl_rock(L, 104, 9, 106, 15);
    lvl_rock(L, 107, 7, 114, 15);
    lvl_rock(L, 115, 9, 117, 15);
    lvl_rock(L, 118, 11, 119, 15);
    lvl_put(L, "letter", 109, 4);
    lvl_put(L, "bushpirate", 112, 6);
    lvl_put(L, "mosquito", 113, 3);

    // ---- The last stretch of sand ----
    lvl_ground(L, 120, 150, 13);
    lvl_put(L, "umbrella", 126, 12);
    lvl_rect(L, 123, 5, 130, 5, T_ONEWAY);
    lvl_put(L, "letter", 127, 4);
    lvl_gems(L, 124, 125, 4);
    lvl_put(L, "bushpirate", 134, 12);
    lvl_put(L, "oyster", 139, 12);
    lvl_put(L, "letter", 138, 9);
    lvl_put(L, "mosquito", 144, 8);
    lvl_put(L, "flag", 147, 12);
    lvl_put(L, "egg", 148, 12);

    // ---- Count Skeeterfang's beach: two umbrellas to bounce up and stomp it, two planks ----
    lvl_ground(L, 151, 199, 13);
    L.arena = [152, 180];
    lvl_put(L, "umbrella", 158, 12);
    lvl_rect(L, 162, 10, 164, 10, T_ONEWAY);
    lvl_rect(L, 168, 10, 170, 10, T_ONEWAY);
    lvl_put(L, "umbrella", 174, 12);
    lvl_put(L, "boss_skeeter", 166, 12);
    lvl_put(L, "door", 188, 12);
    lvl_put(L, "palm", 192, 12);
    return L;
}

/// Level 9: Sunset Shore. The beach again, as the sun goes down: no sunbathers now, only
/// pirates in the bushes, crabs on the sand and mosquitoes. Halfway, a log gate blocks the
/// way: its switch is in a den in the rock, behind speed blocks that only SNUG-ATTACK breaks
/// (alone, a partner comes in a crate). At the end, the pirates' ship, afloat
/// off the shore, with THE BOMBARD on its deck lobbing bombs: only THE SLINGSHOT gets a snake up
/// there. Beat it and the ship sinks (levels 10-12 follow it down to the deep and its wreck),
/// clearing the way to the exit on the rocks.
/// Reach: rock steps are 2-3 tiles; the gate (11 tall) and the deck (8 above the sand and the
/// sea) are out of any jump's reach; letters at most 3 above a floor or the water.
function level_sunset()
{
    var L = lvl_create("SUNSET SHORE", 206, 16, "", make_colour_rgb(70, 30, 100), make_colour_rgb(255, 150, 90));
    L.tileset = ts_beach2;
    L.bg = [spr_bg_sunset_far, spr_bg_clouds, spr_bg_beach_near];
    L.bg_tint = make_colour_rgb(255, 175, 160);
    L.cloud_drift = 0.5;
    L.deco = "beach";
    L.vine_odds = 100000;
    L.mushrooms = false;

    // ---- The sand at sundown: a crab, a pirate in a bush ----
    lvl_ground(L, 0, 20, 13);
    lvl_put(L, "start", 3, 12);
    lvl_put(L, "palm", 1, 12);
    lvl_gems(L, 5, 7, 11);
    lvl_put(L, "letter", 9, 10);
    lvl_put(L, "crab", 12, 12);
    lvl_put(L, "bushpirate", 17, 12);

    // ---- Rocks: up and over ----
    lvl_rock(L, 21, 11, 23, 15);
    lvl_rock(L, 24, 9, 28, 15);
    lvl_rock(L, 29, 11, 30, 15);
    lvl_put(L, "letter", 26, 6);
    lvl_gems(L, 24, 25, 7);
    lvl_put(L, "mosquito", 28, 4);

    // ---- Sand: crabs and a pirate ----
    lvl_ground(L, 31, 107, 13);
    lvl_put(L, "crab", 35, 12);
    lvl_put(L, "letter", 38, 10);
    lvl_put(L, "bushpirate", 44, 12);
    lvl_put(L, "mosquito", 48, 8);
    lvl_put(L, "crab", 52, 12);
    lvl_put(L, "letter", 55, 10);
    lvl_put(L, "flag", 58, 12);

    // ---- The gate. The switch is in a den in the rock (76-82), behind two speed blocks:
    //      SNUG-ATTACK from the sand to the left flings a snake in through them. ----
    lvl_combo(L, "snug", 66, 12, 1, "switch");
    lvl_put(L, "letter", 63, 10);
    lvl_rock(L, 76, 10, 82, 15);
    lvl_rect(L, 77, 11, 80, 12, T_EMPTY);
    lvl_rect(L, 76, 11, 76, 12, T_SPEED);
    lvl_put(L, "switch", 80, 12);
    lvl_put(L, "letter", 79, 8);
    lvl_gate(L, 86, 12, 11);

    // ---- Past the gate: more sand, crabs and pirates ----
    lvl_put(L, "crab", 92, 12);
    lvl_put(L, "letter", 95, 10);
    lvl_put(L, "bushpirate", 100, 12);
    lvl_put(L, "mosquito", 104, 7);

    // ---- A tide pool between two rocks ----
    lvl_rock(L, 108, 11, 110, 15);
    lvl_ground(L, 111, 118, 14);
    lvl_water(L, 111, 11, 118, 13);
    lvl_rock(L, 119, 11, 121, 15);
    lvl_rock(L, 122, 12, 123, 15);
    lvl_put(L, "letter", 115, 8);
    lvl_put(L, "mosquito", 114, 5);

    // ---- The last stretch of sand ----
    lvl_ground(L, 124, 176, 13);
    lvl_put(L, "crab", 128, 12);
    lvl_put(L, "letter", 131, 10);
    lvl_put(L, "bushpirate", 136, 12);
    lvl_put(L, "crab", 141, 12);
    lvl_put(L, "letter", 144, 10);
    lvl_put(L, "flag", 148, 12);
    lvl_put(L, "egg", 149, 12);
    lvl_put(L, "palm", 151, 12);

    // ---- The shore, the sea and the ship: THE BOMBARD up on the deck (8 tiles above the
    //      sand); THE SLINGSHOT from the sand. The exit is on the rocks past the ship. ----
    // (The bombard wakes, and starts firing, only once a snake is down on its beach.)
    L.arena = [158, 197];
    L.shore = [166, 13];
    lvl_combo(L, "sling", 170, 12, 1, "boss");
    lvl_ground(L, 177, 197, 15);
    lvl_water(L, 177, 13, 197, 14);
    lvl_ship(L, 187, 13, [181, 5, 194, 14], [201, 12]);
    lvl_put(L, "boss_bombard", 184, 4);
    lvl_rock(L, 198, 13, 205, 15);
    return L;
}

/// Level 13: the volcano. A tall climb, not a long walk: up a smoking mountain, ledge by ledge
/// (rock ledges and logs in diagonal staircases between the cliffs), past scorpions and dips of
/// lava in the ledges. Every step is at most 2 rows up and 2 tiles across: a plain jump does
/// it. (Two higher logs with gems are a bonus: Sockee's double jump, or Peto's rocket straight
/// up through them.) Halfway, a slab of rock closes the climb: the way on is a ledge 10 rows
/// up, out of every jump's reach. Peto slingshots Sockee up there, and Sockee kicks the spring
/// on it down for Peto (a big spring once it lands). Alone, the partner comes in a crate.
/// Imps, met here for the first time, creep after a snake that turns its back on them.
/// Mango, an orange monkey, stays a few ledges higher all the way, hiding behind a rock and
/// throwing honey that sticks a snake to the spot for a while; the higher the snakes climb, the
/// higher he leaps. At the top, Granitor the rock monster: quick, hard to catch, it rolls,
/// quakes and throws rocks. Mango, scared behind his rock, throws honey at it, and stuck in
/// honey it's easy to hit. Beaten, it has no letter: Mango gives the snakes the last one.
function level_volcano()
{
    var L = lvl_create("MOUNT EMBERFANG", 36, 124, "", make_colour_rgb(60, 12, 32), make_colour_rgb(232, 96, 44));
    L.tileset = ts_volcano;
    L.bg = [spr_bg_volcano_far, spr_bg_clouds, spr_bg_volcano_near];
    L.bg_tint = make_colour_rgb(255, 170, 150);
    L.cloud_drift = 0.3;
    L.deco = "volcano";
    L.vine_odds = 2;
    L.mushrooms = false;
    L.vertical = true;
    L.dark = 0.2;
    L.dark_col = make_colour_rgb(40, 0, 12);

    // The cliffs on both sides, all the way up, and the foot of the mountain.
    lvl_rect(L, 0, 0, 1, 123, T_SOLID);
    lvl_rect(L, 34, 0, 35, 123, T_SOLID);
    lvl_ground(L, 0, 35, 121);
    lvl_rect(L, 25, 121, 28, 121, T_SPIKES);      // a pool of lava sunk in the ground
    lvl_put(L, "start", 4, 120);
    lvl_gems(L, 8, 11, 119);
    lvl_put(L, "scorpion", 17, 120);

    // ---- The climb to the slab: staircases zigzagging up (bottom first) ----
    lvl_rect(L, 2, 119, 5, 119, T_SOLID);
    lvl_rect(L, 8, 117, 11, 117, T_SOLID);
    lvl_rect(L, 14, 115, 17, 115, T_SOLID);
    lvl_rect(L, 20, 113, 23, 113, T_ONEWAY);
    lvl_rect(L, 25, 111, 30, 111, T_SOLID);
    lvl_rect(L, 30, 109, 33, 109, T_SOLID);
    lvl_rect(L, 25, 107, 28, 107, T_ONEWAY);
    lvl_rect(L, 18, 105, 23, 106, T_SOLID);
    lvl_rect(L, 20, 105, 21, 105, T_SPIKES);      // a dip of lava in the ledge
    lvl_rect(L, 13, 103, 16, 103, T_SOLID);
    lvl_rect(L, 7, 101, 10, 101, T_ONEWAY);
    lvl_rect(L, 2, 99, 5, 99, T_SOLID);
    lvl_rect(L, 8, 97, 11, 97, T_SOLID);
    lvl_rect(L, 13, 95, 18, 95, T_SOLID);
    lvl_rect(L, 20, 93, 23, 93, T_SOLID);
    lvl_rect(L, 26, 91, 29, 91, T_SOLID);
    lvl_rect(L, 30, 89, 33, 89, T_ONEWAY);
    lvl_rect(L, 24, 87, 28, 88, T_SOLID);
    lvl_rect(L, 26, 87, 27, 87, T_SPIKES);      // a dip of lava in the ledge
    lvl_rect(L, 19, 85, 22, 85, T_SOLID);
    lvl_rect(L, 13, 83, 16, 83, T_SOLID);
    lvl_rect(L, 7, 81, 10, 81, T_ONEWAY);
    lvl_rect(L, 2, 79, 5, 79, T_SOLID);
    lvl_rect(L, 8, 77, 13, 77, T_SOLID);
    lvl_rect(L, 14, 75, 17, 75, T_SOLID);
    lvl_rect(L, 20, 73, 23, 73, T_ONEWAY);
    lvl_rect(L, 26, 71, 29, 71, T_SOLID);
    lvl_rect(L, 30, 69, 33, 69, T_SOLID);

    // ---- The slab: a floor of rock right across, with a hole on the right to jump up through.
    //      The way on is the ledge 10 rows up on the left: Peto slingshots Sockee up there, and
    //      Sockee pulls the switch on it, which drops a zigzag of logs from the slab up to the
    //      ledge for Peto to climb (L.switch_logs: [x1, x2, row] each, see obj_switch). ----
    lvl_rect(L, 2, 66, 29, 66, T_SOLID);
    lvl_rect(L, 33, 66, 33, 66, T_SOLID);
    lvl_rect(L, 2, 56, 11, 56, T_SOLID);
    lvl_put(L, "switch", 5, 55);
    L.switch_logs = [[17, 20, 64], [13, 15, 62], [17, 19, 60], [13, 15, 58]];
    lvl_combo(L, "sling", 20, 65, -1, "switch", [2, 10, 56]);
    lvl_put(L, "flag", 24, 65);
    lvl_put(L, "super_egg", 26, 65);   // two players only

    // ---- On up from the high ledge to the summit ----
    lvl_rect(L, 14, 54, 17, 54, T_ONEWAY);
    lvl_rect(L, 20, 52, 23, 52, T_ONEWAY);
    lvl_rect(L, 25, 50, 29, 50, T_SOLID);
    lvl_rect(L, 30, 48, 33, 48, T_SOLID);
    lvl_rect(L, 24, 46, 28, 47, T_SOLID);
    lvl_rect(L, 26, 46, 27, 46, T_SPIKES);      // a dip of lava in the ledge
    lvl_rect(L, 19, 44, 22, 44, T_SOLID);
    lvl_rect(L, 13, 42, 16, 42, T_ONEWAY);
    lvl_rect(L, 7, 40, 10, 40, T_SOLID);
    lvl_rect(L, 2, 38, 6, 38, T_SOLID);
    lvl_rect(L, 8, 36, 11, 36, T_SOLID);
    lvl_rect(L, 14, 34, 17, 34, T_SOLID);
    lvl_rect(L, 19, 32, 24, 33, T_SOLID);
    lvl_rect(L, 21, 32, 22, 32, T_SPIKES);      // a dip of lava in the ledge
    lvl_rect(L, 26, 30, 29, 30, T_SOLID);
    lvl_rect(L, 30, 28, 33, 28, T_ONEWAY);
    lvl_rect(L, 25, 26, 28, 26, T_SOLID);
    lvl_rect(L, 19, 24, 22, 24, T_SOLID);
    lvl_rect(L, 24, 22, 27, 22, T_ONEWAY);
    lvl_rect(L, 28, 20, 31, 20, T_ONEWAY);
    lvl_rect(L, 24, 18, 27, 18, T_ONEWAY);
    lvl_rect(L, 27, 16, 31, 16, T_ONEWAY);

    // Two higher logs with gems: Sockee double jumps to them, Peto rockets straight up.
    lvl_rect(L, 20, 89, 23, 89, T_ONEWAY);
    lvl_gems(L, 20, 23, 88);
    lvl_rect(L, 14, 30, 17, 30, T_ONEWAY);
    lvl_gems(L, 14, 17, 29);

    // Scorpions on the wider ledges.
    lvl_put(L, "scorpion", 27, 110);
    lvl_put(L, "scorpion", 15, 94);
    lvl_put(L, "scorpion", 10, 76);
    lvl_put(L, "scorpion", 27, 49);
    lvl_put(L, "scorpion", 4, 37);

    // Checkpoints, health and letters on the way up.
    lvl_put(L, "flag", 5, 98);
    lvl_put(L, "flag", 9, 35);
    lvl_put(L, "egg", 14, 82);
    lvl_put(L, "egg", 16, 33);
    lvl_put(L, "letter", 9, 115);
    lvl_put(L, "letter", 21, 111);
    lvl_put(L, "letter", 14, 101);
    lvl_put(L, "letter", 9, 95);
    lvl_put(L, "letter", 21, 91);
    lvl_put(L, "letter", 20, 83);
    lvl_put(L, "letter", 3, 77);
    lvl_put(L, "letter", 21, 71);
    lvl_put(L, "letter", 21, 50);
    lvl_put(L, "letter", 20, 42);
    lvl_put(L, "letter", 27, 28);
    lvl_gems(L, 14, 17, 114);
    lvl_gems(L, 19, 22, 84);
    lvl_gems(L, 7, 10, 52);
    lvl_gems(L, 25, 28, 24);

    // Mango's perches: a rock at the end of a ledge every two or so ledges (bottom first), so
    // he's always in sight a little way up. Over the slab he sits on a nook in the right-hand
    // cliff (too high for a plain jump) and watches the snakes work out the way on.
    lvl_perch(L, 17, 114);
    lvl_perch(L, 30, 110);
    lvl_perch(L, 32, 108);
    lvl_perch(L, 25, 106);
    lvl_perch(L, 13, 102);
    lvl_perch(L, 3, 98);
    lvl_perch(L, 18, 94);
    lvl_perch(L, 28, 90);
    lvl_perch(L, 24, 86);
    lvl_perch(L, 15, 82);
    lvl_perch(L, 2, 78);
    lvl_perch(L, 16, 74);
    lvl_perch(L, 29, 70);
    lvl_rect(L, 31, 61, 33, 61, T_SOLID);
    lvl_perch(L, 32, 60);
    lvl_perch(L, 3, 55);
    lvl_perch(L, 25, 49);
    lvl_perch(L, 32, 47);
    lvl_perch(L, 19, 43);
    lvl_perch(L, 8, 39);
    lvl_perch(L, 11, 35);
    lvl_perch(L, 24, 31);
    lvl_perch(L, 28, 29);
    lvl_perch(L, 25, 25);
    lvl_perch(L, 20, 23);
    lvl_put(L, "monkey", 17, 114);

    // A few imps to meet on the way up (they're new here: the canyon beyond is full of them).
    lvl_put(L, "imp", 24, 116);
    lvl_put(L, "imp", 12, 62);
    lvl_put(L, "imp", 28, 36);

    // ---- The summit: a floor of rock (a hole on the right to jump up through from the last
    //      log); Granitor; Mango's hiding rock; the exit ----
    lvl_rect(L, 2, 14, 27, 14, T_SOLID);
    lvl_rect(L, 31, 14, 33, 14, T_SOLID);
    L.arena = [2, 33];
    L.monkey_hide = [4 * TILE + 16, 14 * TILE];
    lvl_put(L, "boss_golem", 14, 13);
    lvl_put(L, "door", 32, 13);
    return L;
}

/// Level 14: Cinder Canyon, past the volcano. A red-rock canyon full of pits and pools of
/// lava; overhangs whose cracks drip lava (and where bats hang); fire pipes in the rock pillars
/// that breathe jets of fire across the way every few seconds (sparks first: the warning).
/// Imps creep after a snake that turns its back on them, and spit fire; face them and they fade
/// away. At the end, Ignaroth the dragon: he flies and breathes fire down, across and in rings,
/// and only his tail can be hurt, best when he slams it down on the ground.
/// Reach: pits 3-4 tiles; pillars 3 high (or 2 above a step); logs 4 above the floor.
function level_canyon()
{
    var L = lvl_create("CINDER CANYON", 190, 16, "", make_colour_rgb(90, 24, 20), make_colour_rgb(232, 116, 64));
    L.tileset = ts_canyon;
    L.bg = [spr_bg_canyon_far, spr_bg_clouds, spr_bg_canyon_near];
    L.bg_tint = make_colour_rgb(255, 196, 176);
    L.cloud_drift = 0.4;
    L.deco = "volcano";
    L.vine_odds = 3;
    L.mushrooms = false;

    // ---- The way in ----
    lvl_ground(L, 0, 20, 13);
    lvl_put(L, "start", 3, 12);
    lvl_gems(L, 6, 9, 11);
    lvl_put(L, "letter", 11, 10);
    lvl_put(L, "imp", 17, 9);

    // ---- Under an overhang: lava dripping, bats; then a pillar with a fire pipe low down ----
    lvl_ground(L, 24, 44, 13);
    lvl_rect(L, 26, 0, 40, 4, T_SOLID);
    lvl_drip(L, 29, 5, 0);
    lvl_drip(L, 34, 5, 50);
    lvl_drip(L, 38, 5, 100);
    lvl_put(L, "bat", 31, 5);
    lvl_put(L, "bat", 36, 5);
    lvl_gems(L, 27, 29, 11);
    lvl_put(L, "letter", 33, 10);
    lvl_put(L, "letter", 40, 10);
    lvl_rect(L, 43, 10, 44, 12, T_SOLID);
    lvl_pipe(L, 42, 12, -1, 5, 0);

    // ---- Pits and imps; a checkpoint; a pool of lava ----
    lvl_ground(L, 45, 52, 13);
    lvl_put(L, "imp", 49, 9);
    lvl_put(L, "letter", 50, 10);
    lvl_ground(L, 56, 62, 13);
    lvl_put(L, "flag", 58, 12);
    lvl_put(L, "egg", 60, 12);
    lvl_put(L, "letter", 61, 10);
    lvl_ground(L, 63, 65, 14);
    lvl_rect(L, 63, 13, 65, 13, T_SPIKES);
    lvl_put(L, "imp", 64, 8);

    // ---- A pillar with pipes both sides (low on the left, high on the right), an overhang ----
    lvl_ground(L, 66, 90, 13);
    lvl_rect(L, 72, 10, 73, 12, T_SOLID);
    lvl_pipe(L, 71, 12, -1, 4, 70);
    lvl_pipe(L, 74, 10, 1, 5, 120);
    lvl_put(L, "letter", 78, 10);
    lvl_put(L, "imp", 80, 9);
    lvl_rect(L, 82, 0, 90, 5, T_SOLID);
    lvl_drip(L, 84, 6, 30);
    lvl_drip(L, 88, 6, 90);
    lvl_put(L, "bat", 86, 6);
    lvl_put(L, "letter", 87, 10);

    // ---- A wide pit, logs with gems above the next stretch, a pillar with a long pipe ----
    lvl_ground(L, 95, 110, 13);
    lvl_rect(L, 99, 9, 104, 9, T_ONEWAY);
    lvl_gems(L, 99, 101, 8);
    lvl_put(L, "letter", 103, 8);
    lvl_put(L, "imp", 104, 6);
    lvl_put(L, "letter", 106, 10);
    lvl_rect(L, 109, 10, 110, 12, T_SOLID);
    lvl_pipe(L, 108, 12, -1, 6, 40);

    // ---- A checkpoint; lava under an overhang (more drips, more bats) ----
    lvl_ground(L, 114, 130, 13);
    lvl_put(L, "flag", 116, 12);
    lvl_ground(L, 121, 123, 14);
    lvl_rect(L, 121, 13, 123, 13, T_SPIKES);
    lvl_rect(L, 118, 0, 128, 4, T_SOLID);
    lvl_drip(L, 120, 5, 0);
    lvl_drip(L, 125, 5, 75);
    lvl_put(L, "bat", 122, 5);
    lvl_put(L, "bat", 127, 5);
    lvl_put(L, "letter", 124, 10);
    lvl_put(L, "imp", 126, 8);
    lvl_put(L, "letter", 129, 10);

    // ---- Up a step onto a tall pillar, past two pipes, and down again ----
    lvl_ground(L, 131, 150, 13);
    lvl_rect(L, 134, 11, 135, 12, T_SOLID);
    lvl_rect(L, 136, 9, 137, 12, T_SOLID);
    lvl_rect(L, 139, 11, 140, 12, T_SOLID);
    lvl_pipe(L, 133, 12, -1, 5, 20);
    lvl_pipe(L, 138, 10, 1, 6, 110);
    lvl_put(L, "letter", 144, 10);
    lvl_put(L, "imp", 145, 9);
    lvl_put(L, "egg", 148, 12);

    // ---- Ignaroth's canyon: open sky, two logs to reach up to his tail ----
    lvl_ground(L, 154, 189, 13);
    L.arena = [156, 186];
    lvl_rect(L, 162, 9, 165, 9, T_ONEWAY);
    lvl_rect(L, 175, 9, 178, 9, T_ONEWAY);
    lvl_put(L, "boss_dragon", 171, 6);
    lvl_put(L, "door", 188, 12);
    return L;
}

/// Level 15: Emberbloom Fields, beyond the canyon at dusk: ash meadows where lovely ember
/// flowers grow (get close and they slap), among the canyon's pits, lava, dripping overhangs,
/// fire pipes, bats and imps. At the end, Malvira the imp queen: like her imps she creeps up
/// while your back is turned and fades when you face her, but she stops to cast fire (fans,
/// rings, spirals, rain), and while she casts she can be hit.
/// Reach: pits 3-4 tiles; logs 4 above the floor; pillars 2 above a step.
function level_fields()
{
    var L = lvl_create("EMBERBLOOM FIELDS", 190, 16, "", make_colour_rgb(60, 20, 56), make_colour_rgb(220, 96, 120));
    L.tileset = ts_canyon;
    L.bg = [spr_bg_canyon_far, spr_bg_clouds, spr_bg_canyon_near];
    L.bg_tint = make_colour_rgb(220, 170, 230);
    L.cloud_drift = 0.3;
    L.deco = "volcano";
    L.vine_odds = 3;
    L.mushrooms = false;

    // ---- The way in: the first flower ----
    lvl_ground(L, 0, 18, 13);
    lvl_put(L, "start", 3, 12);
    lvl_gems(L, 6, 8, 11);
    lvl_put(L, "eflower", 13, 12);
    lvl_put(L, "letter", 16, 10);

    // ---- Over a pit: a flower and an imp, logs with gems, a pillar with a pipe ----
    lvl_ground(L, 22, 40, 13);
    lvl_put(L, "eflower", 26, 12);
    lvl_put(L, "imp", 30, 8);
    lvl_rect(L, 31, 9, 34, 9, T_ONEWAY);
    lvl_gems(L, 31, 33, 8);
    lvl_put(L, "letter", 34, 8);
    lvl_rect(L, 38, 10, 39, 12, T_SOLID);
    lvl_pipe(L, 37, 12, -1, 4, 0);
    lvl_put(L, "letter", 42, 9);

    // ---- A wide pit; an overhang dripping lava, bats, flowers below; a checkpoint ----
    lvl_ground(L, 45, 60, 13);
    lvl_rect(L, 47, 0, 57, 4, T_SOLID);
    lvl_drip(L, 49, 5, 0);
    lvl_drip(L, 53, 5, 60);
    lvl_drip(L, 56, 5, 110);
    lvl_put(L, "bat", 51, 5);
    lvl_put(L, "bat", 55, 5);
    lvl_put(L, "flag", 46, 12);
    lvl_put(L, "eflower", 51, 12);
    lvl_put(L, "letter", 54, 10);
    lvl_put(L, "eflower", 58, 12);
    lvl_ground(L, 61, 63, 14);
    lvl_rect(L, 61, 13, 63, 13, T_SPIKES);

    // ---- A ledge over the path with a flower guarding a letter; a pillar with two pipes ----
    lvl_ground(L, 64, 80, 13);
    lvl_rect(L, 66, 11, 67, 12, T_SOLID);
    lvl_rect(L, 68, 9, 73, 9, T_SOLID);
    lvl_put(L, "eflower", 72, 8);
    lvl_put(L, "letter", 70, 7);
    lvl_put(L, "imp", 70, 11);
    lvl_rect(L, 76, 10, 77, 12, T_SOLID);
    lvl_pipe(L, 75, 12, -1, 4, 60);
    lvl_pipe(L, 78, 10, 1, 5, 140);
    lvl_put(L, "letter", 79, 7);

    // ---- A checkpoint, then a garden of flowers: walk through them, or over them on the logs ----
    lvl_ground(L, 84, 100, 13);
    lvl_put(L, "flag", 86, 12);
    lvl_put(L, "egg", 87, 12);
    lvl_rect(L, 89, 9, 99, 9, T_ONEWAY);
    lvl_put(L, "eflower", 91, 12);
    lvl_put(L, "eflower", 95, 12);
    lvl_put(L, "eflower", 99, 12);
    lvl_gems(L, 90, 93, 8);
    lvl_put(L, "letter", 96, 8);
    lvl_put(L, "letter", 93, 11);

    // ---- Over a pit; under a long overhang (drips, bats, imps), past a pool of lava ----
    lvl_ground(L, 105, 125, 13);
    lvl_rect(L, 107, 0, 120, 4, T_SOLID);
    lvl_drip(L, 109, 5, 20);
    lvl_drip(L, 113, 5, 80);
    lvl_drip(L, 118, 5, 130);
    lvl_put(L, "bat", 111, 5);
    lvl_put(L, "bat", 116, 5);
    lvl_put(L, "imp", 110, 8);
    lvl_put(L, "letter", 110, 10);
    lvl_ground(L, 114, 116, 14);
    lvl_rect(L, 114, 13, 116, 13, T_SPIKES);
    lvl_put(L, "imp", 119, 8);
    lvl_put(L, "eflower", 122, 12);
    lvl_put(L, "letter", 124, 10);

    // ---- Up a step onto a tall pillar past two pipes, a last flower, health ----
    lvl_ground(L, 126, 145, 13);
    lvl_rect(L, 130, 11, 131, 12, T_SOLID);
    lvl_rect(L, 132, 9, 133, 12, T_SOLID);
    lvl_rect(L, 135, 11, 136, 12, T_SOLID);
    lvl_pipe(L, 129, 12, -1, 5, 30);
    lvl_pipe(L, 134, 9, 1, 5, 120);
    lvl_put(L, "letter", 132, 7);
    lvl_put(L, "eflower", 140, 12);
    lvl_put(L, "letter", 142, 10);
    lvl_put(L, "egg", 144, 12);

    // ---- Malvira's field: open ground, two logs ----
    lvl_ground(L, 149, 189, 13);
    L.arena = [151, 186];
    lvl_rect(L, 157, 9, 160, 9, T_ONEWAY);
    lvl_rect(L, 175, 9, 178, 9, T_ONEWAY);
    lvl_put(L, "boss_imp", 168, 12);
    lvl_put(L, "door", 188, 12);
    return L;
}

/// Level 16: the swamps at night. Dark, but for flocks of blue fireflies, and the colours shift
/// from blue-green to purple on the way. Sticky mud pools (boost out of them), spiky snails,
/// frogs in the bushes, slapping ivy and mosquitoes (lead them to the frogs!). At the end,
/// Queen Croakella.
function level_swamp()
{
    var L = lvl_create("MURKMIRE SWAMP", 190, 16, "", make_colour_rgb(6, 34, 40), make_colour_rgb(26, 92, 88));
    L.tileset = ts_swamp;
    L.bg = [spr_bg_swamp_far, spr_bg_swamp_mist, spr_bg_swamp_near];
    L.bg_tint = make_colour_rgb(110, 200, 180);
    L.cloud_drift = 0.4;
    L.deco = "swamp";
    L.vine_odds = 2;
    L.mushrooms = true;
    L.dark = 0.62;
    L.dark_col = make_colour_rgb(4, 26, 30);
    // From blue-green at the start to purple at the end.
    L.shift = { top: make_colour_rgb(22, 6, 44), bottom: make_colour_rgb(92, 44, 120), tint: make_colour_rgb(180, 130, 230), dark: make_colour_rgb(22, 6, 36) };

    // ---- The way in: fireflies, a little mud pool to jump (or wade), a snail ----
    lvl_ground(L, 0, 11, 13);
    lvl_put(L, "start", 3, 12);
    lvl_flies(L, 6, 9);
    lvl_gems(L, 7, 9, 11);
    lvl_ground(L, 12, 15, 15);
    lvl_mud(L, 12, 13, 15, 14);
    lvl_flies(L, 14, 9);
    lvl_put(L, "letter", 14, 10);
    lvl_ground(L, 16, 37, 13);
    lvl_put(L, "snail", 22, 12);
    lvl_flies(L, 25, 8);
    lvl_put(L, "letter", 27, 11);

    // ---- A frog's bush, a mud pool with a log over it, a mosquito, another frog ----
    lvl_put(L, "letter", 30, 10);
    lvl_put(L, "frog", 33, 12);
    lvl_ground(L, 38, 43, 15);
    lvl_mud(L, 38, 13, 43, 14);
    lvl_rect(L, 39, 10, 42, 10, T_ONEWAY);
    lvl_gems(L, 39, 42, 9);
    lvl_flies(L, 41, 7);
    lvl_ground(L, 44, 50, 13);
    lvl_put(L, "mosquito", 46, 8);
    lvl_put(L, "letter", 49, 11);
    lvl_put(L, "frog", 47, 12);     // (off the slingshot spot by the trees)
    lvl_ground(L, 54, 72, 13);

    // ---- Under the old trees: slapping ivy hangs from the branches (lash it with the tongue to
    // swipe it aside). Up on the treetops, a super gem: THE SLINGSHOT gets a snake up there. ----
    lvl_rect(L, 58, 5, 69, 8, T_SOLID);
    lvl_put(L, "super_gem", 64, 4);
    lvl_put(L, "gem", 62, 4);
    lvl_put(L, "gem", 66, 4);
    lvl_combo(L, "sling", 55, 12, 1, "gem", [58, 69, 5]);
    lvl_ivy(L, 60, 8);
    lvl_ivy(L, 64, 8);
    lvl_ivy(L, 68, 8);
    lvl_flies(L, 62, 11);
    lvl_put(L, "letter", 66, 12);
    lvl_put(L, "flag", 72, 12);
    lvl_put(L, "egg", 74, 12);
    lvl_ground(L, 73, 79, 13);

    // ---- A wide mud pool: one log to hop across on, or boost out ----
    lvl_ground(L, 80, 87, 15);
    lvl_mud(L, 80, 13, 87, 14);
    lvl_rect(L, 83, 10, 84, 10, T_ONEWAY);
    lvl_flies(L, 84, 7);
    lvl_put(L, "letter", 86, 11);
    lvl_ground(L, 88, 103, 13);
    lvl_put(L, "mosquito", 90, 8);
    lvl_put(L, "snail", 93, 12);
    lvl_put(L, "frog", 98, 12);
    lvl_put(L, "letter", 101, 10);
    lvl_flies(L, 96, 9);

    // ---- Up on a mound (a snail on top), then more ivy and a frog-free stretch ----
    lvl_rect(L, 104, 10, 109, 12, T_SOLID);
    lvl_ground(L, 104, 126, 13);
    lvl_put(L, "snail", 107, 9);
    lvl_put(L, "letter", 106, 7);
    lvl_flies(L, 108, 6);
    lvl_rect(L, 112, 5, 122, 8, T_SOLID);
    lvl_put(L, "super_gem", 118, 4);
    lvl_put(L, "gem", 116, 4);
    lvl_put(L, "gem", 120, 4);
    lvl_combo(L, "sling", 110, 12, 1, "gem", [112, 122, 5]);
    lvl_ivy(L, 114, 8);
    lvl_ivy(L, 119, 8);
    lvl_flies(L, 117, 11);
    lvl_put(L, "letter", 121, 11);
    lvl_put(L, "flag", 125, 12);

    // ---- A last mud pool, a mosquito and a frog, health before the queen ----
    lvl_ground(L, 127, 131, 15);
    lvl_mud(L, 127, 13, 131, 14);
    lvl_flies(L, 129, 9);
    lvl_ground(L, 132, 146, 13);
    lvl_put(L, "mosquito", 134, 8);
    lvl_put(L, "frog", 140, 12);
    lvl_put(L, "letter", 143, 10);
    lvl_put(L, "egg", 145, 12);

    // ---- Queen Croakella's pond-side: open ground, two logs, fireflies over it ----
    lvl_ground(L, 149, 189, 13);
    L.arena = [151, 188];   // (out to the level's end: no corner by the door where she can't reach)
    lvl_rect(L, 156, 9, 159, 9, T_ONEWAY);
    lvl_rect(L, 176, 9, 179, 9, T_ONEWAY);
    lvl_flies(L, 155, 6);
    lvl_flies(L, 168, 5);
    lvl_flies(L, 181, 6);
    lvl_put(L, "boss_frog", 168, 12);
    lvl_put(L, "door", 188, 12);
    return L;
}

function level_list()
{
    return [level_greenleaf, level_mushroom, level_tangleroot, level_emberstone, level_shadowrock, level_bonepit, level_beach, level_bay, level_sunset, level_grotto, level_deep, level_wreck, level_volcano, level_canyon, level_fields, level_swamp];
}
