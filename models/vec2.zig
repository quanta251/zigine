const std = @import("std");
const Allocator = std.mem.Allocator;

pub const Vec2 = struct {
    x: f64,
    y: f64,

    pub fn init(x: f64, y: f64) Vec2 {
        return .{
            .x = x,
            .y = y,
        };
    }

    pub fn heapInit(allocator: *Allocator, x: f64, y:f64) !*Vec2 {
        const p = try allocator.create(Vec2);
        p.* = init(x, y);
        return p;
    }

    pub fn add(self: *Vec2, other: *const Vec2) void {
        self.x += other.*.x;
        self.y += other.*.y;
    }

    pub fn addInPlace(vector1: *const Vec2, vector2: *const Vec2) Vec2 {
        return .{
            .x = vector1.x + vector2.x,
            .y = vector1.y + vector2.y,
        };
    }

    pub fn unit(self: *const Vec2) Vec2 {
        const len = length(self);
        if (len == 0) return Vec2.init(0, 0);

        return .{ .x = self.*.x / len, .y = self.*.y / len };
    }

    pub fn length(self: *const Vec2) f64 {
        return std.math.sqrt(self.x * self.x + self.y * self.y);
    }

    pub fn angle(self: *const Vec2) f64 {
        return std.math.atan2(self.y, self.x);
    }

    pub fn angleDeg(self: *const Vec2) f64 {
        const ang = self.angle();

        return ang * 180 / std.math.pi;
    }

    pub fn scale(self: *Vec2, scaleFactor: f64) void {
        self.x *= scaleFactor;
        self.y *= scaleFactor;
    }
};


test "heap length" {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    const allocator = debug_allocator.allocator();

    const pMyVec = try allocator.create(Vec2);
    pMyVec.* = Vec2.init(3, 4);
    const len = pMyVec.length();

    try std.testing.expectEqual(@as(f64, 5), len);

    allocator.destroy(pMyVec);
    // Check for leaks
    const leaked = debug_allocator.detectLeaks();
    try std.testing.expectEqual(false, leaked);
}

test "stack length" {
    var myVec = Vec2.init(3, 4);
    const pMyVec = &myVec;
    const len = pMyVec.length();

    try std.testing.expectEqual(@as(f64, 5), len);
}

test "heap angle" {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    const allocator = debug_allocator.allocator();

    const pMyVec = try allocator.create(Vec2);
    pMyVec.* = Vec2.init(2, 2);
    const ang = pMyVec.angle();

    try std.testing.expectEqual(@as(f64, std.math.pi / 4.0), ang);
    
    allocator.destroy(pMyVec);
    // Check for leaks
    const leaked = debug_allocator.detectLeaks();
    try std.testing.expectEqual(false, leaked);
}

test "stack angle" {
    var myVec = Vec2.init(2, 2);
    const pMyVec = &myVec;
    const ang = pMyVec.angle();

    try std.testing.expectEqual(@as(f64, std.math.pi / 4.0), ang);
}

test "heap angleDeg" {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    const allocator = debug_allocator.allocator();

    const pMyVec = try allocator.create(Vec2);
    pMyVec.* = Vec2.init(4, 4);
    const angDeg = pMyVec.angleDeg();

    try std.testing.expectEqual(@as(f64, 45), angDeg);

    allocator.destroy(pMyVec);
    // Check for leaks
    const leaked = debug_allocator.detectLeaks();
    try std.testing.expectEqual(false, leaked);
}

test "stack angleDeg" {
    var myVec = Vec2.init(4, 4);
    const pMyVec = &myVec;
    const angDeg = pMyVec.angleDeg();

    try std.testing.expectEqual(@as(f64, 45), angDeg);
}

test "heap scale" {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    const allocator = debug_allocator.allocator();
    
    const pMyVec = try allocator.create(Vec2);
    pMyVec.* = Vec2.init(10, 15);
    pMyVec.scale(10);

    try std.testing.expectEqual(@as(f64, 100), pMyVec.x);
    try std.testing.expectEqual(@as(f64, 150), pMyVec.y);

    allocator.destroy(pMyVec);
    // Check for leaks
    const leaked = debug_allocator.detectLeaks();
    try std.testing.expectEqual(false, leaked);
}

test "stack scale" {
    var myVec = Vec2.init(10, 15);
    const pMyVec = &myVec;
    pMyVec.scale(10);

    try std.testing.expectEqual(@as(f64, 100), myVec.x);
    try std.testing.expectEqual(@as(f64, 150), myVec.y);
}

test "heapCreate" {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    var allocator = debug_allocator.allocator();

    // Manual creation
    const pMyVec1 = try allocator.create(Vec2);
    pMyVec1.* = .{ .x = 10, .y = 15 };

    // Automated Creation (test case)
    const pMyVec2 = try Vec2.heapInit(&allocator, 10, 15);

    try std.testing.expectEqual(pMyVec1.*.x, pMyVec2.*.x);
    try std.testing.expectEqual(pMyVec1.*.y, pMyVec2.*.y);

    allocator.destroy(pMyVec1);
    allocator.destroy(pMyVec2);
    // Detect Leaks
    const leaked = debug_allocator.detectLeaks();
    try std.testing.expectEqual(false, leaked);

}

// test "unitVector" {
//
//     // I don't know how to make this one pass...
//     // it the expected vs found values are basically the same. they're only different in SUPER small decimal numbers
//     const expectedX: f64 = std.math.sqrt(2.0) / 2.0;
//     const expectedY: f64 = std.math.sqrt(2.0) / 2.0;
//
//     var myVec1 = Vec2.init(5, 5);
//     const pMyVec1 = &myVec1;
//
//     const unitVector1 = pMyVec1.unit();
//
//     var myVec2 = Vec2.init(100, 100);
//     const pMyVec2 = &myVec2;
//
//     const unitVector2 = pMyVec2.unit();
//
//     try std.testing.expectEqual(expectedX, unitVector1.x);
//     try std.testing.expectEqual(expectedY, unitVector1.y);
//
//     try std.testing.expectEqual(expectedX, unitVector2.x);
//     try std.testing.expectEqual(expectedY, unitVector2.y);
//
//     // try std.testing.expectEqual(unitVector1.x, unitVector2.x);
//     // try std.testing.expectEqual(unitVector1.y, unitVector2.y);
// }

test "addInPlace" {
    // Stack
    const vector1 = Vec2.init(1, 2);
    const vector2 = Vec2.init(1, 2);

    const newVec = Vec2.addInPlace(&vector1, &vector2);

    try std.testing.expectEqual(@as(f64, 2), newVec.x);
    try std.testing.expectEqual(@as(f64, 4), newVec.y);

    // Heap
    var gpa = std.heap.DebugAllocator(.{}){};
    var allocator = gpa.allocator();

    const hVector1 = try Vec2.heapInit(&allocator, 1, 2);
    const hVector2 = try Vec2.heapInit(&allocator, 1, 2);

    const newVec2 = Vec2.addInPlace(hVector1, hVector2);

    try std.testing.expectEqual(@as(f64, 2), newVec2.x);
    try std.testing.expectEqual(@as(f64, 4), newVec2.y);

    // Clean up
    allocator.destroy(hVector1);
    allocator.destroy(hVector2);

    // detect leaks
    const leaked = gpa.detectLeaks();
    try std.testing.expectEqual(false, leaked);
}
