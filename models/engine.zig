const std = @import("std");
const Particle = @import("particle.zig").Particle;
const Vec2 = @import("vec2.zig").Vec2;
const Spring = @import("spring.zig").Spring;

pub const Simulation = struct {
    particles: []Particle,
    gravity: Vec2,
    spring_list: std.ArrayList(*Spring),
    spring_list_inited: bool,
    allocator: *std.mem.Allocator,

    pub fn init(allocator: *std.mem.Allocator, particles: []Particle, gravity: Vec2) Simulation {
        return .{
            .particles = particles,
            .gravity = gravity,
            .allocator = allocator,
            .spring_list = std.ArrayList(*Spring).init(allocator.*),
            .spring_list_inited = true,
        };
    }

    pub fn deinit(self: *Simulation) void {
        if (self.spring_list_inited) {
            for (self.spring_list.items) |spring| {
                self.allocator.destroy(spring);
            }
            self.spring_list.deinit();
            self.spring_list_inited = false;
        }
    }

    pub fn step(self: *Simulation, dt: f64) !void {
        // 1. Clear Forces on all particles
        for (self.particles) |*p| p.clearForces();

        // 2. Apply Global Forces (gravity)
        for (self.particles) |*p| {
            const forceGravity = Vec2.init(self.gravity.x * p.mass, self.gravity.y * p.mass);
            p.addForce(&forceGravity);
        }


        // 3. Local Forces (springs etc)
        _ = try self.addLocalForces();
        self.applyLocalForces();


        //4. Integrate
        for (self.particles) |*p| {
            p.integrate(dt);    
        }
    }

    fn addLocalForces(self: *Simulation) !void {
        // Example naive local force creator (creates springs for close particles)
        // This will only create a spring if one does not already exist for the pair
        for (self.particles, 0..) |*p1, i| {
            for (self.particles[i+1..]) |*p2| {
                const distance = Vec2.init(p1.position.x - p2.position.x, p1.position.y - p2.position.y).length();
                if (distance < 5) {
                    try self.addSpring(p1, p2, 1, 1.5);
                }

            }
        }
    }

    fn applyLocalForces(self: *Simulation) void {
        if (self.spring_list_inited) {
            for (self.spring_list.items) |spring| {
                spring.apply();
            }
        }
    }

    pub fn addSpring(self: *Simulation, a: *Particle, b: *Particle, rest_length: f64, k: f64) !void {
        if (!self.spring_list_inited) {
            // Initialize list if not already exist
            self.spring_list = std.ArrayList(*Spring).init(self.allocator.*);
            self.spring_list_inited = true;
        }

        // check for duplicates
        for (self.spring_list.items) |s| {
            if ((s.a == a and s.b == b) or (s.a == b and s.b == a)) {
                return; // do nothing--it's already there...
            }
        }

        const s = try self.allocator.create(Spring);
        s.* = Spring{
            .a = a,
            .b = b,
            .rest_length = rest_length,
            .k = k,
        };

        try self.spring_list.append(s);
    }

    pub fn cleanup(self: *Simulation) void {
        self.deinit();
    }
};
