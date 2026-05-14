const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const box2d_dep = b.dependency("box2d", .{});

    const box2d_mod = b.addModule("box2d", .{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    box2d_mod.addIncludePath(box2d_dep.path("include"));
    box2d_mod.addCSourceFiles(.{
        .root = box2d_dep.path("src"),
        .flags = &.{
            "-std=gnu17",
        },
        .files = &.{
            "aabb.c",
            "arena_allocator.c",
            "array.c",
            "bitset.c",
            "body.c",
            "broad_phase.c",
            "constraint_graph.c",
            "contact.c",
            "contact_solver.c",
            "core.c",
            "distance.c",
            "distance_joint.c",
            "dynamic_tree.c",
            "geometry.c",
            "hull.c",
            "id_pool.c",
            "island.c",
            "joint.c",
            "manifold.c",
            "math_functions.c",
            "motor_joint.c",
            "mouse_joint.c",
            "mover.c",
            "prismatic_joint.c",
            "revolute_joint.c",
            "sensor.c",
            "shape.c",
            "solver.c",
            "solver_set.c",
            "table.c",
            "timer.c",
            "types.c",
            "weld_joint.c",
            "wheel_joint.c",
            "world.c",
        },
    });

    const box2d_lib = b.addLibrary(.{
        .name = "box2d",
        .root_module = box2d_mod,
    });
    box2d_lib.installHeadersDirectory(box2d_dep.path("include"), "", .{});
    b.installArtifact(box2d_lib);

    // Samples application is disabled in this fork because its lazy
    // dependencies (glfw, imgui, enkiTS) are not yet compatible with
    // Zig 0.16. The library itself builds cleanly on 0.16.
    const testing = b.option(bool, "test", "Enable test applications (examples, benchmarks) — currently disabled on 0.16") orelse false;
    if (testing) {
        @panic("samples build is disabled on Zig 0.16 in this fork");
    }
}
