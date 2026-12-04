/// An imp: a little floating demon of the canyon. While the nearest snake has its back to it,
/// it's solid and creeps after the snake (through rock and all), and close enough it spits a
/// fireball at it. When the snake turns to face it, it covers its eyes and fades away: a ghost
/// that can't touch or be touched, until the snake turns its back again. So the only way to
/// get it is a stomp while you're facing away from it.
/// Frames: floating A, floating B, casting, shy (faded). is_harmless() only uses image_index,
/// so online both PCs agree.
event_inherited();
hw = 14;
hh = 14;
points = 300;
image_speed = 0;
spit_t = 0;             // >0: about to spit (the casting pose)
spit_cd = 90;
t = random(10);
is_harmless = function() { return floor(image_index) == 3; };
