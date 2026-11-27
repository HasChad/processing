const std = @import("std");
const rl = @import("raylib");
const c = @import("../common.zig");
const rp = c.colors;

const SCALE: u32 = 10;
const CANVAS_W: u32 = c.SCREEN_W / SCALE;
const CANVAS_H: u32 = c.SCREEN_H / SCALE;
const GRID_SIZE: u32 = CANVAS_W * CANVAS_H;

pub fn run(rand: std.Random) anyerror!void {
    _ = rand;

    var A: [GRID_SIZE]f32 = @splat(1.0);
    var B: [GRID_SIZE]f32 = @splat(0.0);
    var Anext: [GRID_SIZE]f32 = @splat(0.0);
    var Bnext: [GRID_SIZE]f32 = @splat(0.0);
    const d1 = 1.0;
    const d2 = 0.5;
    const f = 0.055;
    const k = 0.062;

    const cx = CANVAS_W / 2;
    const cy = CANVAS_H / 2;
    for (cy - 2..cy + 3) |y| {
        for (cx - 2..cx + 3) |x| {
            A[y * CANVAS_W + x] = 0;
            B[y * CANVAS_W + x] = 1;
        }
    }

    var pixels: [GRID_SIZE]rl.Color = @splat(rp.base);

    const tex = try rl.loadTextureFromImage(rl.genImageColor(CANVAS_W, CANVAS_H, .black));
    defer rl.unloadTexture(tex);

    while (!rl.windowShouldClose() and !rl.isKeyPressed(.q)) {
        // diffusion update
        for (0..GRID_SIZE) |i| {
            Anext[i] = A[i];
            Bnext[i] = B[i];

            const x = i % CANVAS_W;
            const y = i / CANVAS_W;

            const l = x > 0;
            const r = x < CANVAS_W - 1;
            const u = y > 0;
            const d = y < CANVAS_H - 1;

            // chem A
            if (l) Anext[i] += A[i - 1] * d1 * 0.2;
            if (r) Anext[i] += A[i + 1] * d1 * 0.2;
            if (u) Anext[i] += A[i - CANVAS_W] * d1 * 0.2;
            if (d) Anext[i] += A[i + CANVAS_W] * d1 * 0.2;

            if (l and u) Anext[i] += A[i - 1 - CANVAS_W] * d1 * 0.05;
            if (l and d) Anext[i] += A[i - 1 + CANVAS_W] * d1 * 0.05;
            if (r and u) Anext[i] += A[i + 1 - CANVAS_W] * d1 * 0.05;
            if (r and d) Anext[i] += A[i + 1 + CANVAS_W] * d1 * 0.05;

            Anext[i] += -1 * A[i] * d1;
            Anext[i] -= A[i] * B[i] * B[i];
            Anext[i] += f * (1 - A[i]);

            // chem B
            if (l) Bnext[i] += B[i - 1] * d2 * 0.2;
            if (r) Bnext[i] += B[i + 1] * d2 * 0.2;
            if (u) Bnext[i] += B[i - CANVAS_W] * d2 * 0.2;
            if (d) Bnext[i] += B[i + CANVAS_W] * d2 * 0.2;

            if (l and u) Bnext[i] += B[i - 1 - CANVAS_W] * d2 * 0.05;
            if (l and d) Bnext[i] += B[i - 1 + CANVAS_W] * d2 * 0.05;
            if (r and u) Bnext[i] += B[i + 1 - CANVAS_W] * d2 * 0.05;
            if (r and d) Bnext[i] += B[i + 1 + CANVAS_W] * d2 * 0.05;

            Bnext[i] += -1 * B[i] * d2;
            Bnext[i] += A[i] * B[i] * B[i];
            Bnext[i] -= (k + f) * B[i];
        }

        A = Anext;
        B = Bnext;

        // pixel color update
        for (&pixels, 0..) |*pixel, i| {
            const ca = std.math.clamp(A[i], 0, 1);
            const cb = std.math.clamp(B[i], 0, 1);
            pixel.* = rl.Color.init(@intFromFloat(ca * 255), @intFromFloat(cb * 255), 0, 255);
        }

        // Draw
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.updateTexture(tex, &pixels);
        rl.drawTextureEx(tex, rl.Vector2.init(0, 0), 0, SCALE, .white);

        c.drawFPS();
    }
}
