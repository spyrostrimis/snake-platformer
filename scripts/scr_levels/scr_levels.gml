/// Every level is a GameMaker room (Asset Browser: Levels), built in the Room Editor.
/// level_list() below is the order they are played in. A level room has these layers:
///
///   Markers     (instance layer) Things that only tell the game where something is; they are
///               never made in the game. obj_level_start: where the snakes start (their feet).
///               obj_zone_water, obj_zone_mud, obj_zone_current, obj_zone_switch_log: stretch
///               them over the area (a current's speed goes in its Creation Code: vx = 1.8; vy = 0;).
///               obj_mark_arena: stretch it over the part of the level the boss may roam.
///               obj_mark_shore (the bombard's shore), obj_mark_perch and obj_mark_monkey_hide
///               (Mango the monkey's perches and hiding place).
///               obj_zone_trigger: stretch it over the area where an ember flower or a flock of
///               blue lights notices the snakes. It belongs to the one nearest its middle.
///   Collision   (tile layer, tileset ts_collision) What the snakes and creatures stand on. Tile
///               1 solid, 2 one-way log, 3 spikes (lava in the volcano levels), 4 cracked block,
///               5 speed block, 6 fire pipe. The game reads it and never draws it.
///   Instances   (instance layer) The creatures, items, doors, bosses... exactly where they are
///               placed. A thing's own settings go in its Creation Code (a gate's rows = 4;, a
///               fire pipe's dir, len and phase, a pirate skeleton's pirate = true; ...).
///               Other instance layers work too (Props, Behind_Instances), in their own depth.
///   Deco        (asset layer) Sprites, drawn as placed. Torches, lanterns, anemones and crystals
///               light up a dark level. Other asset layers work too (Behind: the sunken ship).
///               Particle Systems dropped on an asset layer play there too, with their position,
///               scale, rotation and colour as set in the room.
///   Tiles       (tile layer) The art, drawn as painted, with any tileset. More tile layers work
///               too. A room with no art tiles at all is drawn from Collision with its tileset.
///   Near, Far, Top  (background layers) The scenery behind the level, drawn with its sprite,
///               tint (Colour) and position as set. In the game it scrolls slower than the level
///               (parallax): the room shows it as it looks with the camera at the bottom-left of
///               the level. Horizontal Speed makes it drift (the clouds). Any other background
///               layer with a sprite works too; how fast each one scrolls: level_parallax.
///   Sky         (background layer) Its Colour is the sky at the horizon; the sky fades up to
///               sky_top (Creation Code). Give it a sprite and that picture fills the sky instead.
///   Effects     A layer's Effect (Hue, Colourise, Greyscale... in its properties) and Effect
///               layers work as in the Room Editor: the same sprites, recoloured per layer.
///
/// The room's Creation Code sets the level's look and rules (see level_defaults for all of
/// them), e.g.  name = "GREENLEAF GROVE";  music = "mus_forest.ogg";  dark = 0.4;
/// Layers keep their order: a layer above Instances is drawn in front of the creatures.

/// The levels, in the order they are played.
function level_list()
{
    return [rm_greenleaf, rm_mushroom, rm_tangleroot, rm_emberstone, rm_shadowrock, rm_bonepit,
            rm_beach, rm_bay, rm_sunset, rm_grotto, rm_deep, rm_wreck,
            rm_fields, rm_volcano, rm_canyon, rm_swamp];
}

/// Every level setting and its default. A level room's Creation Code changes what it needs.
function level_defaults()
{
    return {
        name: "NEW LEVEL",
        music: undefined,           // a file, e.g. "mus_forest.ogg" (undefined: the area's tune)
        sky_top: make_colour_rgb(22, 40, 140),      // the sky gradient's top colour
        sky_bottom: make_colour_rgb(96, 168, 236),  // and its horizon (the Sky layer's Colour sets it)
        sky_sprite: undefined,      // (the Sky layer's sprite, if it has one)
        parallax: {},               // scroll speeds for background layers, e.g. { Trees: [0.5, 0.7] } (see level_parallax)
        tileset: ts_jungle,         // for a room with no art tiles (drawn from Collision), and the logs a switch drops
        deco: "jungle",             // the style: jungle, cave, bone, sea, ship, beach, swamp or volcano
        dark: 0,                    // 0 to 1: a shadow of colour dark_col over the view
        dark_col: make_colour_rgb(10, 4, 16),
        swim: "surface",            // "surface": snakes float at the top of water; "free": they swim anywhere
        vertical: false,            // a level that climbs upwards (the camera follows up and down)
        shift: undefined,           // the swamp's dusk: { top, bottom, tint, dark } colours it turns to
        auto_deco: false,           // true: plants, vines and crystals sprinkled on the ground by the game
        mushrooms: true,            // (auto_deco) mushrooms among them
        vine_odds: 3,               // (auto_deco) a vine under 1 in (vine_odds + 1) ledge tiles
    };
}

/// Runs a room's or an instance's Creation Code on struct _target: what it sets lands there.
function level_run_code(_code, _target)
{
    if (!(is_method(_code) || (is_numeric(_code) && _code >= 0))) return;
    try { with (_target) _code(); }
    catch (_err) { show_debug_message("Level room Creation Code failed: " + string(_err.message)); }
}

/// A level's name, without building it (for the Developer option "Start at level").
function level_name_of(_rm)
{
    var _info = room_get_info(_rm, false, false, false, false, false);
    var _l = level_defaults();
    level_run_code(_info.creationCode, _l);
    return _l.name;
}

/// How background layer _name scrolls against the camera: [x, y] (0: stays put on screen, as
/// far away as the sky; 1: moves with the level), then for a level that climbs upwards how much
/// it sinks as the snakes climb ([rate, most pixels]). A room's Creation Code can set its own:
/// parallax = { Trees: [0.5, 0.7] };
function level_parallax(_l, _name)
{
    var _p = _l.parallax[$ _name];
    if (is_array(_p)) return [_p[0], _p[1], array_length(_p) > 2 ? _p[2] : 0.04, array_length(_p) > 3 ? _p[3] : 100];
    switch (_name)
    {
        case "Near": return [0.6, 0.75, 0.06, 150];     // hills, near rock
        case "Far":  return [0.82, 0.85, 0.03, 90];     // mountains, far rock
        case "Top":  return [0.9, 0.92, 0.02, 40];      // clouds, stalactites
    }
    return [0.7, 0.8, 0.04, 100];
}

/// The tiles an area marker (stretched from its top-left corner) covers: [x1, y1, x2, y2].
function level_cells(_x, _y, _w, _h)
{
    return [round(_x / TILE), round(_y / TILE), round((_x + _w) / TILE) - 1, round((_y + _h) / TILE) - 1];
}

/// Gives each trigger zone in _zones to one ember flower or flock of blue lights in _things (as
/// its trigger): the closest pairs first, a zone's middle to a creature inside it before any
/// outside it. A creature left without one makes its own (see its Create event).
function level_give_triggers(_things, _zones)
{
    var _pairs = [];
    for (var _i = 0; _i < array_length(_things); _i++)
    {
        var _t = _things[_i];
        if (_t.obj != obj_eflower && _t.obj != obj_fireflies) continue;
        for (var _k = 0; _k < array_length(_zones); _k++)
        {
            var _z = _zones[_k];
            var _d = point_distance(_t.x, _t.y, (_z[0] + _z[2]) / 2, (_z[1] + _z[3]) / 2);
            if (!point_in_rectangle(_t.x, _t.y, _z[0], _z[1], _z[2], _z[3])) _d += 10000;
            array_push(_pairs, { thing: _t, zone: _k, dist: _d });
        }
    }
    array_sort(_pairs, function(_a, _b) { return sign(_a.dist - _b.dist); });
    var _used = [];
    for (var _i = 0; _i < array_length(_pairs); _i++)
    {
        var _p = _pairs[_i];
        if (variable_struct_exists(_p.thing.vars, "trigger") || array_contains(_used, _p.zone)) continue;
        _p.thing.vars.trigger = _zones[_p.zone];
        array_push(_used, _p.zone);
    }
}

/// Reads level room _rm into a level: its settings, collision grid, areas, art, sprites and
/// things to make. obj_game.load_level builds it.
function level_read(_rm)
{
    var _info = room_get_info(_rm, false, true, true, true, true);
    var _l = level_defaults();
    level_run_code(_info.creationCode, _l);
    _l.room = _rm;
    _l.w = max(1, ceil(_info.width / TILE));
    _l.h = max(1, ceil(_info.height / TILE));
    _l.grid = array_create(_l.w);
    for (var _x = 0; _x < _l.w; _x++) _l.grid[_x] = array_create(_l.h, T_EMPTY);
    _l.water = [];
    _l.mud = [];
    _l.currents = [];
    _l.rocks = [];
    _l.switch_logs = [];
    _l.perches = [];
    _l.monkey_hide = [0, 0];
    _l.shore = undefined;
    _l.arena = undefined;
    _l.start = [3 * TILE + 16, (_l.h - 4) * TILE + 20];
    _l.art = [];            // tile layers: { name, depth, visible, tileset, x, y, w, h, tiles }
    _l.sprite_layers = [];  // asset layers: { name, depth, visible, sprites: [...], particles: [...] }
    _l.backs = [];          // background layers with a sprite: { name, depth, visible, sprite, ... }
    _l.things = [];         // { obj, x, y, xs, ys, angle, colour, alpha, index, vars, layer, depth }
    _l.has_art = false;
    _l.inst_depth = 0;

    // The layers: Collision into the grid, the art, the sprites; and which layer holds each instance.
    var _layer_of = {};
    for (var _i = 0; _i < array_length(_info.layers); _i++) if (_info.layers[_i].name == "Instances") _l.inst_depth = _info.layers[_i].depth;
    for (var _i = 0; _i < array_length(_info.layers); _i++)
    {
        var _ly = _info.layers[_i];
        var _sprites = [];
        var _particles = [];
        for (var _k = 0; _k < array_length(_ly.elements); _k++)
        {
            var _e = _ly.elements[_k];
            switch (_e.type)
            {
                case layerelementtype_instance:
                    _layer_of[$ string(_e.inst_id)] = _ly;
                    break;

                case layerelementtype_tilemap:
                    var _ox = round(_e.x / TILE), _oy = round(_e.y / TILE);
                    if (_ly.name == "Collision")
                    {
                        for (var _c = 0; _c < array_length(_e.tiles); _c++)
                        {
                            var _t = tile_get_index(_e.tiles[_c]);
                            var _gx = _ox + (_c mod _e.width), _gy = _oy + (_c div _e.width);
                            if (_t >= T_SOLID && _t <= T_PIPE && _gx >= 0 && _gy >= 0 && _gx < _l.w && _gy < _l.h) _l.grid[_gx][_gy] = _t;
                        }
                    }
                    else
                    {
                        for (var _c = 0; _c < array_length(_e.tiles) && !_l.has_art; _c++) if (tile_get_index(_e.tiles[_c]) != 0) _l.has_art = true;
                        array_push(_l.art, { name: _ly.name, depth: _ly.depth, visible: _ly.visible, tileset: _e.tileset_index,
                                             x: _e.x, y: _e.y, w: _e.width, h: _e.height, tiles: _e.tiles });
                    }
                    break;

                case layerelementtype_sprite:
                    array_push(_sprites, _e);
                    break;

                case layerelementtype_particlesystem:
                    array_push(_particles, _e);
                    break;

                case layerelementtype_background:
                    if (_ly.name == "Sky")
                    {
                        _l.sky_bottom = _e.blendColour & $FFFFFF;
                        if (sprite_exists(_e.sprite_index)) _l.sky_sprite = _e.sprite_index;
                    }
                    else if (sprite_exists(_e.sprite_index))
                    {
                        array_push(_l.backs, { name: _ly.name, depth: _ly.depth, visible: _ly.visible, sprite: _e.sprite_index,
                                               htiled: _e.htiled, vtiled: _e.vtiled, stretch: _e.stretch, xscale: _e.xscale, yscale: _e.yscale,
                                               colour: _e.blendColour & $FFFFFF, alpha: _e.blendAlpha,
                                               xoff: _ly.xoffset, yoff: _ly.yoffset, hspeed: _ly.hspeed, vspeed: _ly.vspeed,
                                               scroll: level_parallax(_l, _ly.name) });
                    }
                    break;
            }
        }
        if (array_length(_sprites) + array_length(_particles) > 0) array_push(_l.sprite_layers, { name: _ly.name, depth: _ly.depth, visible: _ly.visible, sprites: _sprites, particles: _particles });
    }

    // Layer effects (a layer's Effect in the Room Editor: Hue, Colourise, Greyscale..., or an
    // Effect layer). room_get_info leaves them out, so they are read from the room's layers.
    _l.layer_order = [];    // { name, depth } of every layer, front to back
    for (var _i = 0; _i < array_length(_info.layers); _i++) array_push(_l.layer_order, { name: _info.layers[_i].name, depth: _info.layers[_i].depth });
    array_sort(_l.layer_order, function(_a, _b) { return _a.depth - _b.depth; });
    _l.effects = [];        // { name, depth, fx (its name), params, single (only on its own layer) }
    layer_set_target_room(_rm);
    var _all = layer_get_all();
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _fx = layer_get_fx(_all[_i]);
        if (!is_struct(_fx) || !layer_fx_is_enabled(_all[_i])) continue;
        array_push(_l.effects, { name: layer_get_name(_all[_i]), depth: layer_get_depth(_all[_i]),
                                 fx: fx_get_name(_fx), params: fx_get_parameters(_fx), single: fx_get_single_layer(_fx) });
    }
    layer_reset_target_room();

    var _zones = [];        // the obj_zone_triggers: [x1, y1, x2, y2]

    // The instances, in the room's creation order: markers become level data, the rest things.
    for (var _i = 0; _i < array_length(_info.instances); _i++)
    {
        var _in = _info.instances[_i];
        var _vars = {};
        level_run_code(_in.creation_code, _vars);
        var _name = is_string(_in.object_index) ? _in.object_index : object_get_name(_in.object_index);
        var _w = TILE * abs(_in.xscale), _h = TILE * abs(_in.yscale);
        var _x1 = (_in.xscale < 0) ? _in.x - _w : _in.x;
        var _y1 = (_in.yscale < 0) ? _in.y - _h : _in.y;
        switch (_name)
        {
            case "obj_level_start":      _l.start = [_in.x, _in.y - 12]; break;
            case "obj_zone_water":       array_push(_l.water, level_cells(_x1, _y1, _w, _h)); break;
            case "obj_zone_mud":         array_push(_l.mud, level_cells(_x1, _y1, _w, _h)); break;
            case "obj_zone_current":
                array_push(_l.currents, { x1: _x1, y1: _y1, x2: _x1 + _w, y2: _y1 + _h, vx: _vars[$ "vx"] ?? 1.5, vy: _vars[$ "vy"] ?? 0 });
                break;
            case "obj_zone_switch_log":
                var _sc = level_cells(_x1, _y1, _w, _h);
                array_push(_l.switch_logs, [_sc[0], _sc[2], _sc[1]]);
                break;
            case "obj_zone_trigger":     array_push(_zones, [_x1, _y1, _x1 + _w, _y1 + _h]); break;
            case "obj_mark_arena":       _l.arena = [_x1, _x1 + _w]; break;
            case "obj_mark_shore":       _l.shore = [_in.x, _in.y]; break;
            case "obj_mark_perch":       array_push(_l.perches, [_in.x, _in.y]); break;
            case "obj_mark_monkey_hide": _l.monkey_hide = [_in.x, _in.y]; break;
            default:
                var _obj = asset_get_index(_name);
                if (!object_exists(_obj)) break;
                var _ly = _layer_of[$ string(_in.id)];
                var _col = _in.colour;
                array_push(_l.things, { obj: _obj, x: _in.x, y: _in.y, xs: _in.xscale, ys: _in.yscale, angle: _in.angle,
                                        colour: _col & $FFFFFF, alpha: ((_col >> 24) & 255) / 255, index: _in.image_index, vars: _vars,
                                        layer: is_undefined(_ly) ? "Instances" : _ly.name, depth: is_undefined(_ly) ? _l.inst_depth : _ly.depth });
                break;
        }
    }
    level_give_triggers(_l.things, _zones);
    // Mango climbs his perches from the bottom of the level up.
    array_sort(_l.perches, function(_a, _b) { return _b[1] - _a[1]; });
    return _l;
}
