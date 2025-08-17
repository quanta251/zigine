const std = @import("std");
const vector = @import("vec2.zig");
const Vec2 = vector.Vec2;
const Allocator = std.mem.Allocator;

pub const Particle = struct {
    position: Vec2,
    velocity: Vec2,
    forces: Vec2 = Vec2.init(0, 0),
    mass: f64,

    pub fn init(pos: Vec2, vel: Vec2, m: f64) Particle {
        return .{
            .position = pos,
            .velocity = vel,
            .mass = m,
        };
    }

    pub fn print(self: *const Particle) void {
        std.debug.print("The position is: <{d}, {d}>\n", .{self.position.x, self.position.y});
        std.debug.print("The velocity is: <{d}, {d}>\n", .{self.velocity.x, self.velocity.y});
        std.debug.print("The mass is: {d}\n", .{self.mass});
    }

    pub fn addForce(self: *Particle, force: *const Vec2) void {
        self.forces.x += force.x;
        self.forces.y += force.y;
    }

    pub fn clearForces(self: *Particle) void {
        self.forces.x = 0;
        self.forces.y = 0;
    }

    pub fn integrate(self: *Particle, dt: f64) void {
        const acceleration = Vec2.init(self.forces.x / self.mass, self.forces.y / self.mass);
        self.velocity.x += acceleration.x * dt;
        self.velocity.y += acceleration.y * dt;

        self.position.x += self.velocity.x * dt;
        self.position.y += self.velocity.y * dt;
    }
};

test "Clear Forces" {
    const gravity = Vec2.init(0, -9.81);

    const pos = Vec2.init(0, 0);
    const vel = Vec2.init(0, 0);
    const mass = 10.0;

    var myparticle = Particle.init(pos, vel, mass);
    // Force on objects should be zero
    try std.testing.expectEqual(Vec2.init(0, 0), myparticle.forces);

    // Add forces
    myparticle.addForce(&gravity);

    try std.testing.expectEqualDeep(gravity, myparticle.forces);

    // Clear forces
    myparticle.clearForces();

    // After clearing, the forces should be zero
    try std.testing.expectEqual(Vec2.init(0, 0), myparticle.forces);

}
