const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");

pub const SCREEN_W = 800;
pub const SCREEN_H = 600;

pub const colors = struct {
    pub const base = rl.Color.init(25, 25, 25, 255);
    pub const highlight_med = rl.Color.init(53, 55, 59, 255);
    pub const subtle = rl.Color.init(104, 127, 133, 255);
    pub const overlay = rl.Color.init(50, 50, 50, 255);
    pub const white = rl.Color.init(222, 222, 222, 255);
    pub const red = rl.Color.init(235, 111, 146, 255);
    pub const gold = rl.Color.init(246, 193, 119, 255);
    pub const blue = rl.Color.init(100, 154, 206, 255);
    pub const purple = rl.Color.init(196, 167, 231, 255);
};

pub fn getRainbow(dt: f32) rl.Color {
    const r = std.math.sin(dt);
    const g = std.math.sin(dt + 0.33 * 2.0 * std.math.pi);
    const b = std.math.sin(dt + 0.66 * 2.0 * std.math.pi);

    return rl.Color.init(
        @intFromFloat(r * r * 255),
        @intFromFloat(g * g * 255),
        @intFromFloat(b * b * 255),
        255,
    );
}

pub fn drawFPS() void {
    rl.drawText(rl.textFormat("%i FPS", .{rl.getFPS()}), 5, 5, 20, colors.purple);
}

pub fn colorButton(bounds: rl.Rectangle, text: [:0]const u8, color: rl.Color) bool {
    const props = [_]rg.ControlProperty{
        .border_color_normal,  .base_color_normal,  .text_color_normal,
        .border_color_focused, .base_color_focused, .text_color_focused,
        .border_color_pressed, .base_color_pressed, .text_color_pressed,
    };

    const border = color.brightness(-0.3);
    const values = [_]rl.Color{
        border, color,                  colors.base,
        border, color.brightness(0.2),  colors.base,
        border, color.brightness(-0.2), colors.base,
    };

    var old: [props.len]i32 = undefined;
    for (props, 0..) |p, i| old[i] = rg.getStyle(.button, p);
    defer {
        for (props, 0..) |p, i| rg.setStyle(.button, p, old[i]);
    }

    for (props, values) |p, v| rg.setStyle(.button, p, rl.colorToInt(v));

    return rg.button(bounds, text);
}
