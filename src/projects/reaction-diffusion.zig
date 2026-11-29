const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");
const c = @import("../common.zig");
const rp = c.colors;

const SCALE: u32 = 5;
const CANVAS_W: u32 = c.SCREEN_W / SCALE;
const CANVAS_H: u32 = c.SCREEN_H / SCALE;
const GRID_SIZE: u32 = CANVAS_W * CANVAS_H;

const TOOLBAR_W: f32 = 500;
const TOOLBAR_H = 50;
const TOOLBAR = rl.Rectangle.init(0, c.SCREEN_H - TOOLBAR_H, TOOLBAR_W, TOOLBAR_H);

const Cell = struct {
    a: f32,
    b: f32,

    fn new() Cell {
        return Cell{ .a = 1.0, .b = 0.0 };
    }
};

pub fn run() anyerror!void {
    var play_sim = false;
    var tick_rate: f32 = 60;
    var tick_acc: f32 = 0;

    var cells: [GRID_SIZE]Cell = @splat(Cell.new());
    var buffer: [GRID_SIZE]Cell = @splat(Cell.new());

    const dA = 1.0;
    const dB = 0.5;
    var f: f32 = 0.055;
    var k: f32 = 0.062;

    const cx = CANVAS_W / 2;
    const cy = CANVAS_H / 2;
    for (cy - 2..cy + 3) |y| {
        for (cx - 2..cx + 3) |x| {
            cells[y * CANVAS_W + x].a = 0;
            cells[y * CANVAS_W + x].b = 1;
        }
    }

    var pixels: [GRID_SIZE]rl.Color = @splat(rp.base);
    const tex = try rl.loadTextureFromImage(rl.genImageColor(CANVAS_W, CANVAS_H, .black));
    defer rl.unloadTexture(tex);

    while (!rl.windowShouldClose() and !rl.isKeyPressed(.q)) {
        const m_pos = rl.getMousePosition();
        const in_canvas = m_pos.x > 0 and m_pos.x < c.SCREEN_W and m_pos.y > 0 and m_pos.y < c.SCREEN_H;
        const can_draw = in_canvas and !rl.checkCollisionPointRec(m_pos, TOOLBAR);

        // draw with mouse
        if (rl.isMouseButtonDown(rl.MouseButton.left) and can_draw) {
            const mx: i32 = @trunc(m_pos.x / SCALE);
            const my: i32 = @trunc(m_pos.y / SCALE);

            var dy: i32 = -2;
            while (dy <= 2) : (dy += 1) {
                var dx: i32 = -2;
                while (dx <= 2) : (dx += 1) {
                    const px = mx + dx;
                    const py = my + dy;
                    if (px < 0 or py < 0 or px >= CANVAS_W or py >= CANVAS_H) continue;
                    const i = @as(usize, @intCast(py)) * CANVAS_W + @as(usize, @intCast(px));
                    cells[i].a = 0;
                    cells[i].b = 1;
                }
            }
        }

        if (rl.isMouseButtonDown(rl.MouseButton.right) and can_draw) {
            const mx: i32 = @trunc(m_pos.x / SCALE);
            const my: i32 = @trunc(m_pos.y / SCALE);

            var dy: i32 = -2;
            while (dy <= 2) : (dy += 1) {
                var dx: i32 = -2;
                while (dx <= 2) : (dx += 1) {
                    const px = mx + dx;
                    const py = my + dy;
                    if (px < 0 or py < 0 or px >= CANVAS_W or py >= CANVAS_H) continue;
                    const i = @as(usize, @intCast(py)) * CANVAS_W + @as(usize, @intCast(px));
                    cells[i].a = 1;
                    cells[i].b = 0;
                }
            }
        }

        if (play_sim) {
            const tick_duration: f32 = 1.0 / tick_rate;
            tick_acc += rl.getFrameTime();

            if (tick_acc > tick_duration) {
                for (0..8) |_| {
                    diffusion(&cells, &buffer, dA, dB, f, k);
                    cells = buffer;
                }

                tick_acc -= tick_duration;
            }
        }

        // pixel color update
        for (&pixels, 0..) |*pixel, i| {
            pixel.* = palette(cells[i].b * 2.5);
        }

        // Draw
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.updateTexture(tex, &pixels);
        rl.drawTextureEx(tex, rl.Vector2.init(0, 0), 0, SCALE, .white);

        renderUI(&play_sim, &cells, &tick_rate, &f, &k);

        c.drawFPS();
    }
}

fn diffusion(cells: []Cell, buffer: []Cell, dA: f32, dB: f32, f: f32, k: f32) void {
    for (0..GRID_SIZE) |i| {
        const x = i % CANVAS_W;
        const y = i / CANVAS_W;

        const xl = (x + CANVAS_W - 1) % CANVAS_W;
        const xr = (x + 1) % CANVAS_W;
        const yu = (y + CANVAS_H - 1) % CANVAS_H;
        const yd = (y + 1) % CANVAS_H;

        const L = y * CANVAS_W + xl;
        const R = y * CANVAS_W + xr;
        const U = yu * CANVAS_W + x;
        const D = yd * CANVAS_W + x;
        const UL = yu * CANVAS_W + xl;
        const UR = yu * CANVAS_W + xr;
        const DL = yd * CANVAS_W + xl;
        const DR = yd * CANVAS_W + xr;

        var lapA: f32 = 0.0;
        lapA += cells[L].a * 0.2;
        lapA += cells[R].a * 0.2;
        lapA += cells[U].a * 0.2;
        lapA += cells[D].a * 0.2;
        lapA += cells[UL].a * 0.05;
        lapA += cells[UR].a * 0.05;
        lapA += cells[DL].a * 0.05;
        lapA += cells[DR].a * 0.05;
        lapA -= cells[i].a;

        var lapB: f32 = 0.0;
        lapB += cells[L].b * 0.2;
        lapB += cells[R].b * 0.2;
        lapB += cells[U].b * 0.2;
        lapB += cells[D].b * 0.2;
        lapB += cells[UL].b * 0.05;
        lapB += cells[UR].b * 0.05;
        lapB += cells[DL].b * 0.05;
        lapB += cells[DR].b * 0.05;
        lapB -= cells[i].b;

        buffer[i].a = cells[i].a + dA * lapA;
        buffer[i].a -= cells[i].a * cells[i].b * cells[i].b;
        buffer[i].a += f * (1 - cells[i].a);

        buffer[i].b = cells[i].b + dB * lapB;
        buffer[i].b += cells[i].a * cells[i].b * cells[i].b;
        buffer[i].b -= (k + f) * cells[i].b;
    }
}

fn lerp(a: f32, b: f32, t: f32) f32 {
    return a + (b - a) * t;
}

fn palette(t_in: f32) rl.Color {
    const t = std.math.clamp(t_in, 0, 1);
    // black -> deep purple -> hot pink -> orange -> yellow-white
    const stops = [_][3]f32{
        .{ 0, 0, 0 },
        .{ 60, 10, 120 },
        .{ 230, 40, 130 },
        .{ 255, 160, 40 },
        .{ 255, 250, 200 },
    };
    const s = t * (stops.len - 1);
    const i: usize = @min(@as(usize, @intFromFloat(s)), stops.len - 2);
    const f = s - @as(f32, @floatFromInt(i));
    return rl.Color.init(
        @intFromFloat(lerp(stops[i][0], stops[i + 1][0], f)),
        @intFromFloat(lerp(stops[i][1], stops[i + 1][1], f)),
        @intFromFloat(lerp(stops[i][2], stops[i + 1][2], f)),
        255,
    );
}

fn renderUI(play_sim: *bool, cells: []Cell, tick_rate: *f32, f: *f32, k: *f32) void {
    rl.drawRectangleRec(TOOLBAR, rp.highlight_med);

    switch (play_sim.*) {
        true => {
            rl.drawText("PLAY", 5, 25, 20, .white);
        },
        false => {
            rl.drawText("PAUSE", 5, 25, 20, .white);
        },
    }

    const text = if (play_sim.*) "#132#" else "#131#";
    if (rg.button(.init(10, c.SCREEN_H - 40, 30, 30), text)) {
        switch (play_sim.*) {
            true => {
                play_sim.* = false;
            },
            false => {
                play_sim.* = true;
            },
        }
    }

    if (rg.button(.init(50, c.SCREEN_H - 40, 30, 30), "#28#"))
        @memset(cells, Cell.new());

    _ = rg.sliderBar(
        rl.Rectangle{
            .x = 90,
            .y = c.SCREEN_H - 35,
            .width = 100,
            .height = 20,
        },

        "",
        rl.textFormat("%02.00f", .{tick_rate.*}),
        tick_rate,
        1,
        60,
    );

    _ = rg.sliderBar(
        rl.Rectangle{
            .x = 220,
            .y = c.SCREEN_H - 44,
            .width = 200,
            .height = 16,
        },

        "",
        rl.textFormat("Feed: %.4f", .{f.*}),
        f,
        0.01,
        0.09,
    );

    _ = rg.sliderBar(
        rl.Rectangle{
            .x = 220,
            .y = c.SCREEN_H - 22,
            .width = 200,
            .height = 16,
        },

        "",
        rl.textFormat("Kill: %.4f", .{k.*}),
        k,
        0.04,
        0.07,
    );
}
