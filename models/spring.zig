const std = @import("std");
const Vec2 = @import("vec2.zig").Vec2;
const Particle = @import("particle.zig").Particle;

pub const Spring = struct {
    a: *Particle,
    b: *Particle,
    rest_length: f64,   // m
    k: f64,             // N/m 

    pub fn apply(self: *Spring) void {
        // Calculate the difference vector between points
        const difference = Vec2.init(self.a.position.x - self.b.position.x, self.a.position.y - self.b.position.y);
        const distance = difference.length();   // scalar distance
        if (distance == 0) return;              // do not divide by zero || really not sure i need this...
        const direction = difference.unit();    // unit vector in direction of difference


        // Calculate the spring displacement
        const displacement = distance - self.rest_length;

        // Calculate force
        const aForce = Vec2.init(direction.x * self.k * displacement, direction.y * self.k * displacement);
        self.a.addForce(&aForce);

        const bForce = Vec2.init(-aForce.x, -aForce.y);
        self.b.addForce(&bForce);
    }
};
