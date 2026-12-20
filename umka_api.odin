package umka_lang

UMKA_SHARED :: #config(UMKA_SHARED, false)

when UMKA_SHARED {
    when ODIN_OS == .Linux {
        foreign import lib "linux/libumka.so"
    }
    else when ODIN_OS == .Windows {
        foreign import lib "windows/libumka.dll"
    }
    else {
        foreign import lib "system:umka"
    }
}
else {
    when ODIN_OS == .Linux {
        foreign import lib "linux/libumka_static_linux.a"
    }
    else when ODIN_OS == .Windows {
        foreign import lib "windows/libumka_static.lib"
    }
    else {
        foreign import lib "system:umka"
    }
}

Umka :: struct {}

StackSlot :: struct #raw_union {
    intVal      : i64,    
    uintVal     : u64,    
    ptrVal      : rawptr, 
    realVal     : f64,    
    real32Val   : f32     // Not used in result slots
}

FuncContext :: struct {
    entryOffset: i64,
    params: ^StackSlot,
    result: ^StackSlot,
}

ExternFunc :: #type proc "c" (params: [^]StackSlot, result: ^StackSlot)

HookEvent :: enum {
    UMKA_HOOK_CALL,
    UMKA_HOOK_RETURN,
    UMKA_HOOK_RESUME,

    _,
}

HookFunc :: #type proc "c" (fileName, funcName:cstring, fiberId:i32)

Type :: struct {}

TypeKind :: enum i32 {
    TYPE_NONE,
    TYPE_FORWARD,
    TYPE_VOID,
    TYPE_NULL,          // Base type for 'null' constant only
    TYPE_INT8,
    TYPE_INT16,
    TYPE_INT32,
    TYPE_INT,
    TYPE_UINT8,
    TYPE_UINT16,
    TYPE_UINT32,
    TYPE_UINT,
    TYPE_BOOL,
    TYPE_CHAR,
    TYPE_REAL32,
    TYPE_REAL,
    TYPE_PTR,
    TYPE_ARRAY,
    TYPE_DYNARRAY,
    TYPE_STR,           // Pointer of a special kind that admits assignment of string literals, concatenation and comparison by content
    TYPE_MAP,
    TYPE_STRUCT,
    TYPE_INTERFACE,
    TYPE_CLOSURE,
    TYPE_FIBER,         // Pointer of a special kind
    TYPE_FN
}

DynArray :: struct ($T: typeid)  {
    type: ^Type,
    itemSize: i64,
    data: [^]T
}

Map :: struct {
    type: ^Type,
    root: rawptr,
}

Any :: struct {
    data: rawptr,
    type: rawptr,
}

Closure :: struct {
    entryOffset: i64,
    upvalue: Any
}


Error :: struct {
    fileName: cstring,
    fnName: cstring,
    line, pos, code: i32,
    msg: cstring
}

WarningCallback :: #type proc "c" (warning: ^Error)

ModuleCallback :: #type proc "c" (umka: ^Umka, fileName:cstring) -> cstring

// function typedefs
fn_UmkaAlloc           :: #type proc "c" () -> ^Umka
fn_UmkaInit            :: #type proc "c" (umka: ^Umka, fileName, sourceString: cstring, stackSize: i32, moduleCallback: ModuleCallback, argc: i32, argv: [^]^byte, fileSystemEnabled, implLibsEnabled: bool, warningCallback: WarningCallback) -> bool
fn_UmkaCompile         :: #type proc "c" (umka: ^Umka,) -> bool
fn_UmkaRun             :: #type proc "c" (umka: ^Umka,) -> i32
fn_UmkaCall            :: #type proc "c" (umka: ^Umka, fn: ^FuncContext) -> i32
fn_UmkaFree            :: #type proc "c" (umka: ^Umka,)
fn_UmkaGetError        :: #type proc "c" (umka: ^Umka,) -> ^Error
fn_UmkaAlive           :: #type proc "c" (umka: ^Umka,) -> bool
fn_UmkaAsm             :: #type proc "c" (umka: ^Umka,) -> [^]byte
fn_UmkaAddModule       :: #type proc "c" (umka: ^Umka, fileName, sourceString: cstring) -> bool
fn_UmkaAddFunc         :: #type proc "c" (umka: ^Umka, name: cstring, func: ExternFunc) -> bool
fn_UmkaGetFunc         :: #type proc "c" (umka: ^Umka, moduleName, fnName: cstring, fn: ^FuncContext) -> bool
fn_UmkaGetCallStack    :: #type proc "c" (umka: ^Umka, depth: i32, nameSize: i32, offset: ^i32, fileName, fnName: [^]byte, line:^i32) -> bool
fn_UmkaSetHook         :: #type proc "c" (umka: ^Umka, event: HookEvent, hook: HookFunc)
fn_UmkaAllocData       :: #type proc "c" (umka: ^Umka, size: i32, onFree: ExternFunc) -> rawptr
fn_UmkaIncRef          :: #type proc "c" (umka: ^Umka, ptr: rawptr)
fn_UmkaDecRef          :: #type proc "c" (umka: ^Umka, ptr: rawptr)
fn_UmkaGetMapItem      :: #type proc "c" (umka: ^Umka, umka_map: ^Map, key: rawptr) -> rawptr
fn_UmkaMakeStr         :: #type proc "c" (umka: ^Umka, str: cstring) -> [^]byte
fn_UmkaGetStrLen       :: #type proc "c" (str: [^]u8) -> i32
fn_UmkaMakeDynArray    :: #type proc "c" (umka: ^Umka, array: rawptr, type: ^Type, len: i32)
fn_UmkaGetDynArrayLen  :: #type proc "c" (array: rawptr)
fn_UmkaGetVersion      :: #type proc "c" () -> i32
fn_UmkaGetMemUsage     :: #type proc "c" (umka: ^Umka,) -> i64
fn_UmkaMakeFuncContext :: #type proc "c" (umka: ^Umka, closureType: ^Type, entryOffset:i32, fn: ^FuncContext)
fn_UmkaGetParam        :: #type proc "c" (params: [^]StackSlot, index: i32) -> ^StackSlot
fn_UmkaGetUpValue      :: #type proc "c" (params: [^]StackSlot) -> ^Any
fn_UmkaGetResult       :: #type proc "c" (params, result: [^]StackSlot) -> ^StackSlot
fn_UmkaGetMetadata     :: #type proc "c" (umka: ^Umka,) -> rawptr
fn_UmkaSetMedata       :: #type proc "c" (umka: ^Umka, metadata: rawptr)
fn_UmkaMakeStruct      :: #type proc "c" (umka: ^Umka, type: ^Type)
fn_UmkaGetBaseType     :: #type proc "c" (type: ^Type) -> ^Type
fn_UmkaGetParamType    :: #type proc "c" (params: [^]StackSlot, index: i32) -> ^Type
fn_UmkaGetResultType   :: #type proc "c" (params, result: [^]StackSlot) -> ^Type
fn_UmkaGetFieldType    :: #type proc "c" (structType: ^Type, fieldName: cstring) -> ^Type
fn_UmkaGetMapKeyType   :: #type proc "c" (mapType: ^Type) -> ^Type
fn_UmkaGetMapItemType  :: #type proc "c" (mapType: ^Type) -> ^Type
fn_UmkaAddClosure      :: #type proc "c" (umka: ^Umka, name: cstring, func: ExternFunc, upvalue: rawptr)
fn_UmkaGetFieldName    :: #type proc "c" (structType: ^Type, index: i32) -> cstring
fn_UmkaGetFieldOffset  :: #type proc "c" (structType: ^Type, fieldName: cstring) -> i32
fn_UmkaGetMapKeys      :: #type proc "c" (umka: ^Umka, umka_map: ^Map, keys: rawptr)
fn_UmkaGetTypeKind     :: #type proc "c" (type: ^Type) -> TypeKind
fn_UmkaGetTypeSize     :: #type proc "c" (type: ^Type) -> i32
fn_UmkaGetTypeLen      :: #type proc "c" (type: ^Type) -> i32


API :: struct {
    umkaAlloc           : fn_UmkaAlloc,
    umkaInit            : fn_UmkaInit,
    umkaCompile         : fn_UmkaCompile,
    umkaRun             : fn_UmkaRun,
    umkaCall            : fn_UmkaRun,
    umkaFree            : fn_UmkaFree,
    umkaGetError        : fn_UmkaGetError,
    umkaAlive           : fn_UmkaAlive,
    umkaAsm             : fn_UmkaAsm,
    umkaAddModule       : fn_UmkaAddModule,
    umkaAddFunc         : fn_UmkaAddFunc,
    umkaGetFunc         : fn_UmkaGetFunc,
    umkaGetCallStack    : fn_UmkaGetCallStack,
    umkaSetHook         : fn_UmkaSetHook,
    umkaAllocData       : fn_UmkaAllocData,
    umkaIncRef          : fn_UmkaIncRef,
    umkaDecRef          : fn_UmkaDecRef,
    umkaGetMapItem      : fn_UmkaGetMapItem,
    umkaMakeStr         : fn_UmkaMakeStr,
    umkaGetStrLen       : fn_UmkaGetStrLen,
    umkaMakeDynArray    : fn_UmkaMakeDynArray,
    umkaGetDynArrayLen  : fn_UmkaGetDynArrayLen,
    umkaGetVersion      : fn_UmkaGetVersion,
    umkaGetMemUsage     : fn_UmkaGetMemUsage,
    umkaMakeFuncContext : fn_UmkaMakeFuncContext,
    umkaGetParam        : fn_UmkaGetParam,
    umkaGetUpValue      : fn_UmkaGetUpValue,
    umkaGetResult       : fn_UmkaGetResult,
    umkaGetMetadata     : fn_UmkaGetMetadata,
    umkaSetMetadata     : fn_UmkaSetMedata,
    umkaMakeStruct      : fn_UmkaMakeStruct,
    umkaGetBaseType     : fn_UmkaGetBaseType,
    umkaGetParamType    : fn_UmkaGetParamType,
    umkaGetResultType   : fn_UmkaGetResultType,
    umkaGetFieldType    : fn_UmkaGetFieldType,
    umkaGetMapKeyType   : fn_UmkaGetMapKeyType,
    umkaGetMapItemType  : fn_UmkaGetMapItemType,
    umkaAddClosure      : fn_UmkaAddClosure,
    umkaGetFieldName    : fn_UmkaGetFieldName,
    umkaGetFieldOffset  : fn_UmkaGetFieldOffset,
    umkaGetMapKeys      : fn_UmkaGetMapKeys,
    umkaGetTypeKind     : fn_UmkaGetTypeKind,
    umkaGetTypeSize     : fn_UmkaGetTypeSize,
    umkaGetTypeLen      : fn_UmkaGetTypeLen,
} // UmkaAPI

@(default_calling_convention="c", link_prefix="umka")
foreign lib {
    Alloc           :: proc() -> ^Umka ---
    Init            :: proc(umka: ^Umka, fileName:cstring, sourceString:cstring=nil, stackSize: i32=1024*1024, moduleCallback: ModuleCallback=nil, argc: i32=0, argv: [^]^byte=nil, fileSystemEnabled:bool=false, implLibsEnabled:bool=false, warningCallback: WarningCallback=nil) -> bool ---
    Compile         :: proc(umka: ^Umka,) -> bool ---
    Run             :: proc(umka: ^Umka,) -> i32 ---
    Call            :: proc(umka: ^Umka, fn: ^FuncContext) -> i32 ---
    Free            :: proc(umka: ^Umka,) ---
    GetError        :: proc(umka: ^Umka,) -> ^Error ---
    Alive           :: proc(umka: ^Umka,) -> bool ---
    Asm             :: proc(umka: ^Umka,) -> [^]byte ---
    AddModule       :: proc(umka: ^Umka, fileName, sourceString: cstring) -> bool ---
    AddFunc         :: proc(umka: ^Umka, name: cstring, func: ExternFunc) -> bool ---
    GetFunc         :: proc(umka: ^Umka, moduleName, fnName: cstring, fn: ^FuncContext) -> bool ---
    GetCallStack    :: proc(umka: ^Umka, depth: i32, nameSize: i32, offset: ^i32, fileName, fnName: [^]byte, line:^i32) -> bool ---
    SetHook         :: proc(umka: ^Umka, event: HookEvent, hook: HookFunc) ---
    AllocData       :: proc(umka: ^Umka, size: i32, onFree: ExternFunc=nil) -> rawptr ---
    IncRef          :: proc(umka: ^Umka, ptr: rawptr) ---
    DecRef          :: proc(umka: ^Umka, ptr: rawptr) ---
    GetMapItem      :: proc(umka: ^Umka, umka_map: ^Map, key: rawptr) -> rawptr ---
    MakeStr         :: proc(umka: ^Umka, str: cstring) -> [^]byte ---
    GetStrLen       :: proc(str: [^]u8) -> i32 ---
    MakeDynArray    :: proc(umka: ^Umka, array: rawptr, type: ^Type, len: i32) ---
    GetDynArrayLen  :: proc(array: rawptr) -> i32 ---
    GetVersion      :: proc() -> i32 ---
    GetMemUsage     :: proc(umka: ^Umka,) -> i64 ---
    MakeFuncContext :: proc(umka: ^Umka, closureType: ^Type, entryOffset:i32, fn: ^FuncContext) ---
    GetParam        :: proc(params: [^]StackSlot, index: i32) -> ^StackSlot ---
    GetUpValue      :: proc(params: [^]StackSlot) -> ^Any ---
    GetResult       :: proc(params, result: [^]StackSlot) -> ^StackSlot ---
    GetMetadata     :: proc(umka: ^Umka,) -> rawptr ---
    SetMetadata     :: proc(umka: ^Umka, metadata: rawptr) ---
    MakeStruct      :: proc(umka: ^Umka, type: ^Type) ---
    GetBaseType     :: proc(type: ^Type) -> ^Type ---
    GetParamType    :: proc(params: [^]StackSlot, index: i32) -> ^Type ---
    GetResultType   :: proc(params, result: [^]StackSlot) -> ^Type ---
    GetFieldType    :: proc(structType: ^Type, fieldName: cstring) -> ^Type ---
    GetMapKeyType   :: proc(mapType: ^Type) -> ^Type ---
    GetMapItemType  :: proc(mapType: ^Type) -> ^Type ---
    AddClosure      :: proc(umka: ^Umka, name: cstring, func: ExternFunc, upvalue: rawptr) ---
    GetFieldName    :: proc(structType: ^Type, index: i32) -> cstring ---
    GetFieldOffset  :: proc(structType: ^Type, fieldName: cstring) -> i32 ---
    GetMapKeys      :: proc(umka: ^Umka, umka_map: ^Map, keys: rawptr) ---
    GetTypeKind     :: proc(type: ^Type) -> TypeKind ---
    GetTypeSize     :: proc(type: ^Type) -> i32 ---
    GetTypeLen      :: proc(type: ^Type) -> i32 ---
}

get_api :: #force_inline proc "contextless" (umka: ^Umka) -> ^API {
    return cast(^API) umka
}

get_instance :: #force_inline proc "contextless" (result: ^StackSlot) -> ^Umka {
    return cast(^Umka) result.ptrVal
}
