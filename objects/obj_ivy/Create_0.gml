/// A slapping ivy, hanging from an overhang in the swamps. It sways; when a snake comes under or
/// beside it, it coils back (the warning) and lashes out, slapping the snake away. It can't be
/// beaten: wait for the lash, then go, or lash it with the tongue: that swipes it aside (it
/// swings out of the way, harmless, for a moment) and the way is open. Each PC runs its own
/// ivy (it's scenery, not a creature): the lash only hurts that PC's snakes.
/// Frames: swaying (two), coiled back, lashing (the art lashes right).
image_speed = 0;
state = "sway";         // sway | coil | lash | rest | swiped
swipe_dir = 1;          // swiped: the side it swings out to
swipe_time = 110;       // how long a swipe keeps it out of the way
timer = 0;
t = irandom(60);
facing = 1;
lash_t = 0;

/// A snake's tongue swipes it aside, towards side _dir: it swings up out of the way and can't
/// lash (even a lash coming is cut short) until it swings back down.
swipe = function(_dir)
{
    var _g = obj_game;
    state = "swiped";
    timer = swipe_time;
    swipe_dir = _dir;
    _g.play_sfx(_g.sfx.whip);
    _g.burst(x, y + 50, make_colour_rgb(110, 200, 90), 8);
};
