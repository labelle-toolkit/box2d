# Box2D

This is the [Box2D](https://box2d.org/) physics engine packaged for the Zig build system.

## Usage

Add the dependency to your build.zig.zon:

```shell
zig fetch --save git+https://github.com/allyourcodebase/box2d#main
```

Zig 0.17 removed `@cImport`, so the build example below also needs the
[translate-c](https://codeberg.org/ziglang/translate-c) package (the `zig-0.17.x`
branch) in your build.zig.zon:

```shell
zig fetch --save "git+https://codeberg.org/ziglang/translate-c?ref=zig-0.17.x#cfac21f3199b2b02ce3fd7db652aa456421fe4ab"
```

Use the dependency in your build.zig:

```zig
pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const box2d = b.dependency("box2d", .{
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        // ...
    });
    const box2d_lib = box2d.artifact("box2d");
    exe.root_module.linkLibrary(box2d_lib);

    // Zig 0.17 removed `@cImport`: translate `box2d/box2d.h` with the
    // translate-c package (https://codeberg.org/ziglang/translate-c) and
    // import the resulting module. The headers are the ones the library
    // installs.
    const headers = box2d_lib.getEmittedIncludeTree();
    const Translator = @import("translate_c").Translator;
    const box2d_c: Translator = .init(b.dependency("translate_c", .{}), .{
        .name = "box2d_c",
        .c_source_file = headers.path(b, "box2d/box2d.h"),
        .target = target,
        .optimize = optimize,
    });
    box2d_c.addIncludePath(headers);
    exe.root_module.addImport("box2d_c", box2d_c.mod);

    // ...
}
```

Import and use the C library:

```zig
const c = @import("box2d_c");

pub fn main() void {
    var world_def = c.b2DefaultWorldDef();
    const world = c.b2CreateWorld(&world_def);
    // ...
}
```

## Examples

This build script can also run the official examples. From this repository run:

```shell
zig build -Dtest run
```
