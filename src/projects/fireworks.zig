const std = @import("std");
const rl = @import("raylib");
const c = @import("../common.zig");
const zpc = c.colors;

const FIREWORK_COUNT = 7;
const GRAVITY: f32 = 0.2;

const Particle = struct {
    is_active: bool,
    spawn_timer: f32,
    pos: rl.Vector2,
    vel: rl.Vector2,
    acc: rl.Vector2,

    fn new(rand: std.Random) Particle {
        return Particle{
            .is_active = false,
            .spawn_timer = rand.float(f32) * 5,
            .pos = rl.Vector2.init(rand.float(f32) * c.SCREEN_W, c.SCREEN_H),
            .vel = rl.Vector2.init(0, rand.float(f32) * 5 - 15),
            .acc = rl.Vector2.zero(),
        };
    }

    fn update(self: *Particle) void {
        self.vel = self.vel.add(self.acc);
        self.pos = self.pos.add(self.vel);
        self.acc = self.acc.scale(0);
    }

    fn applyForce(self: *Particle, force: rl.Vector2) void {
        self.acc = self.acc.add(force);
    }

    fn draw(self: Particle) void {
        rl.drawCircleV(self.pos, 5.0, .white);
    }
};

pub fn run(rand: std.Random) anyerror!void {
    var fireworks: [FIREWORK_COUNT]Particle = undefined;

    for (&fireworks) |*firework| {
        firework.* = Particle.new(rand);
    }

    while (!rl.windowShouldClose() and !rl.isKeyPressed(.q)) {
        for (&fireworks) |*firework| {
            if (firework.is_active) {
                firework.applyForce(rl.Vector2.init(0, GRAVITY));
                firework.*.update();

                if (firework.vel.y >= 0) {
                    firework.* = Particle.new(rand);
                }
            } else {
                firework.*.spawn_timer -= rl.getFrameTime();

                if (firework.spawn_timer <= 0) {
                    firework.*.is_active = true;
                }
            }
        }

        // Draw
        rl.beginDrawing();
        defer rl.endDrawing();
        rl.clearBackground(zpc.base);

        for (&fireworks) |*firework| {
            if (firework.is_active) {
                firework.*.draw();
            }
        }

        c.drawFPS();
    }
}
