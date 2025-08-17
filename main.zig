const std = @import("std");
const Particle = @import("models/particle.zig").Particle;
const Simulation = @import("models/engine.zig").Simulation;
const Vec2 = @import("models/vec2.zig").Vec2;

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    var allocator = std.heap.page_allocator;
    const pAllocator: *std.mem.Allocator = &allocator;

    // create two particles in a small array
    var particles_storage: [2]Particle = .{
        Particle.init(Vec2.init(0, 0), Vec2.init(0, 0), 1.0),
        Particle.init(Vec2.init(1.0, 0), Vec2.init(0, 0), 1.0),
    };

    var sim = Simulation.init(pAllocator, particles_storage[0..], Vec2.init(0, -9.81));
    defer sim.deinit();


    // Create an initial spring between the two particles...
    try sim.addSpring(&particles_storage[0], &particles_storage[1], 1.0, 10.0);

    const dt = 0.016;

    for (0..100) |i| {
        try sim.step(dt);
        try stdout.print("Step {d}\n", .{i});
        var idx: usize = 0;
        for (sim.particles) |*p| {
            try stdout.print(" p{d} pos: {d}, {d}\n", .{ idx, p.position.x, p.position.y});
            idx += 1;
        }
    }
    
}
