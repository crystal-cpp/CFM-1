
import os
import sys

opts = Variables()
opts.Add(EnumVariable(
    "platform",
    "Target platform",
    "windows" if sys.platform in ["win32", "cygwin"] else sys.platform,
    allowed_values=("win32", "windows", "linux", "darwin")
))
opts.Add(EnumVariable(
    "target",
    "Compilation target",
    "template_debug",
    allowed_values=("template_debug", "template_release")
))
opts.Add("api_version", "Godot API version", "4.7")

env = Environment(
    variables=opts,
    tools=["mingw"]
)

if env["platform"] == "win32":
    env["platform"] = "windows"

env.Append(CXXFLAGS=[
    "-std=c++23",
    "-DTYPED_METHOD_BIND",
])

env.Append(CPPPATH=[
    "src",
    "Players_Database",
    "godot-cpp/include",
    "godot-cpp/gen/include",
    "godot-cpp/include/godot_cpp"
])

godot_cpp_env = SConscript("godot-cpp/SConstruct")
# godot-cpp's SConstruct appends its static library File node to LIBS.
# Keep that node so SCons can track the real build target and its dependency.
godot_cpp_library = godot_cpp_env["LIBS"][-1]


sources = Glob("src/*.cpp") + Glob("Players_Database/*.cpp")

env.Append(LIBS=[godot_cpp_library])

if env["platform"] == "windows":
    target_ext = ".dll"
    env.Append(LINKFLAGS=["-static", "-static-libgcc", "-static-libstdc++"])
elif env["platform"] == "darwin":
    target_ext = ".dylib"
else:
    target_ext = ".so"

target_path = (
    f"demo/bin/libfootball."
    f"{env['platform']}.{env['target']}.x86_64{target_ext}"
)

library = env.SharedLibrary(
    target=target_path,
    source=sources
)

# The extension must not link until the godot-cpp static library is complete.
Depends(library, godot_cpp_library)

Default(library)
