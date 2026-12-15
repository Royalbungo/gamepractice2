/*
 * register_types.cpp — GDExtension 進入點
 *
 * 把 LostFoundCore 類別註冊進 Godot。
 * 進入符號 lostfound_library_init 需與 lostfound.gdextension 的 entry_symbol 一致。
 */
#include <gdextension_interface.h>

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>

#include "lf_core.h"

using namespace godot;

void lostfound_initialize_modules(ModuleInitializationLevel p_level) {
    if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
    GDREGISTER_CLASS(LostFoundCore);
}

void lostfound_uninitialize_modules(ModuleInitializationLevel p_level) {
    if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
}

extern "C" {
GDExtensionBool GDE_EXPORT lostfound_library_init(
        GDExtensionInterfaceGetProcAddress p_get_proc_address,
        GDExtensionClassLibraryPtr p_library,
        GDExtensionInitialization *r_initialization) {
    GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);

    init_obj.register_initializer(lostfound_initialize_modules);
    init_obj.register_terminator(lostfound_uninitialize_modules);
    init_obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);

    return init_obj.init();
}
}