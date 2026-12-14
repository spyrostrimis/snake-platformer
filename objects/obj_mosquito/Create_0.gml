/// A giant mosquito. It buzzes about its spot; when a snake comes near it stops, points its
/// needle (the warning) and dives at the snake in a straight line, then flies back. The tongue,
/// a stomp or a boost beats it.
/// Frames: wings A, wings B, needle aimed (aiming and diving).
event_inherited();
hw = 16;
hh = 12;
points = 350;
image_speed = 0;
home_x = x;
home_y = y;
t = random(2 * pi);
state = "hover";
timer = 60 + irandom(60);
dive_dir = 0;
follows = obj_game.lvl.deco == "swamp";    // the swamps: it follows the snakes about

/// Snapped up by a frog: gone, with no points and no gem.
eaten = function()
{
    var _g = obj_game;
    _g.burst(x, y, make_colour_rgb(255, 140, 170), 8);
    _g.play_sfx(_g.sfx.gulp);
    if (_g.net_mode == "host") _g.net_event({ t: "kill", i: net_id });
    instance_destroy();
};
