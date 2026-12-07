const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");
const c = @import("common.zig");
const colors = c.colors;

const rain_sketch = @import("projects/rain.zig");
const fractal_tree_sketch = @import("projects/fractal-tree.zig");
const flocking_sketch = @import("projects/flocking.zig");
const verlet_physics_sketch = @import("projects/verlet-physics.zig");
const verlet_chain_sketch = @import("projects/verlet-chain.zig");
const gol_sketch = @import("projects/game-of-life.zig");
const pixel_fire_sketch = @import("projects/pixel-fire.zig");
const falling_sand_sketch = @import("projects/falling-sand.zig");
const wireworld_sketch = @import("projects/wireworld.zig");
const reaction_diffusion_sketch = @import("projects/reaction-diffusion.zig");
const fireworks_sketch = @import("projects/fireworks.zig");

const Project = enum {
    MainMenu,
    Rain,
    FractalTree,
    Flocking,
    VerletPhysics,
    VerletChain,
    GameOfLife,
    PixelFire,
    FallingSand,
    Wireworld,
    ReactionDiffusion,
    Fireworks,
    Quit,
};

pub fn main(init: std.process.Init) anyerror!void {
    const io = init.io;
    const rng_impl: std.Random.IoSource = .{ .io = io };
    const rand = rng_impl.interface();

    rl.initWindow(c.SCREEN_W, c.SCREEN_H, "Zig Processing");
    defer rl.closeWindow();
    rl.setExitKey(.null);
    rl.setTargetFPS(60);

    c.applyTheme();

    var current_project = Project.Fireworks;

    while (!rl.windowShouldClose()) {
        switch (current_project) {
            .MainMenu => {
                mainMenu(&current_project);
                continue; // keep the selection
            },
            .Rain => try rain_sketch.run(rand),
            .FractalTree => try fractal_tree_sketch.run(),
            .Flocking => try flocking_sketch.run(rand),
            .VerletPhysics => try verlet_physics_sketch.run(rand),
            .VerletChain => try verlet_chain_sketch.run(rand),
            .GameOfLife => try gol_sketch.run(),
            .PixelFire => try pixel_fire_sketch.run(rand),
            .FallingSand => try falling_sand_sketch.run(rand),
            .Wireworld => try wireworld_sketch.run(),
            .ReactionDiffusion => try reaction_diffusion_sketch.run(),
            .Fireworks => try fireworks_sketch.run(rand),
            .Quit => break,
        }

        current_project = .MainMenu;
    }
}

fn mainMenu(current_project: *Project) void {
    rl.beginDrawing();
    defer rl.endDrawing();
    rl.clearBackground(c.colors.base);

    const title = "Zig Processing";
    const font_size = 60;
    const width = rl.measureText(title, font_size);
    rl.drawText(
        title,
        @divTrunc(c.SCREEN_W - width, 2),
        20,
        font_size,
        c.getRainbow(@floatCast(rl.getTime())),
    );

    if (btn(0, "Rain")) current_project.* = .Rain;
    if (btn(1, "Fractal Tree")) current_project.* = .FractalTree;
    if (btn(2, "Flocking")) current_project.* = .Flocking;
    if (btn(3, "Verlet Physics")) current_project.* = .VerletPhysics;
    if (btn(4, "Verlet Chain")) current_project.* = .VerletChain;
    if (btn(5, "Game of Life")) current_project.* = .GameOfLife;
    if (btn(6, "Pixel Fire")) current_project.* = .PixelFire;
    if (btn(7, "Falling Sand")) current_project.* = .FallingSand;
    if (btn(8, "Wireworld")) current_project.* = .Wireworld;
    if (btn(9, "Reaction Diffusion")) current_project.* = .ReactionDiffusion;
    if (btn(10, "Fireworks")) current_project.* = .Fireworks;
    if (colorBtn(11, "Quit", c.colors.red)) current_project.* = .Quit;
}

fn btn(row: f32, label: [:0]const u8) bool {
    return rg.button(.init(c.SCREEN_W / 2 - 60, 100 + row * 40, 120, 30), label);
}

fn colorBtn(row: f32, label: [:0]const u8, color: anytype) bool {
    return c.colorButton(.init(c.SCREEN_W / 2 - 60, 120 + row * 40, 120, 30), label, color);
}
