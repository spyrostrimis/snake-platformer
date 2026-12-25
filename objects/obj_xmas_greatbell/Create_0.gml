/// THE GREAT BELL, the way out of Winter Wonderland in place of a door. It rings by itself when
/// the tree has its ornaments (that breaks the reindeer's shield). Once the phrase is found, a
/// snake under it rings it, and the level is done.
event_inherited();
swing = 0;
rung = false;

ring = function()
{
    var _g = obj_game;
    swing = 26;
    xmas_sfx("bell");
    _g.shake(12);
    for (var _i = 0; _i < 24; _i++) _g.burst(x + lengthdir_x(90, _i * 15), y - 170 + lengthdir_y(90, _i * 15), make_colour_rgb(255, 224, 110), 1);
};
