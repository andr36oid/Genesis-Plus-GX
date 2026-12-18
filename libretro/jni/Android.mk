LOCAL_PATH := $(call my-dir)

CORE_DIR       := $(LOCAL_PATH)/../..
TREMOR_SRC_DIR := $(CORE_DIR)/core/sound/tremor

SOURCES_C  :=
WANT_CRC32 := 1
HAVE_CHD   := 1
USE_PER_SOUND_CHANNELS_CONFIG := 1

include $(CORE_DIR)/libretro/Makefile.common

COREFLAGS := -ffast-math -funroll-loops -DINLINE="static inline" -DUSE_LIBTREMOR -DUSE_16BPP_RENDERING -DLSB_FIRST -DBYTE_ORDER=LITTLE_ENDIAN -D__LIBRETRO__ -DFRONTEND_SUPPORTS_RGB565 -DALIGN_LONG -DALIGN_WORD -DM68K_OVERCLOCK_SHIFT=20 -DZ80_OVERCLOCK_SHIFT=20 -DHAVE_YM3438_CORE -DUSE_LIBCHDR -D_7ZIP_ST -DZSTD_DISABLE_ASM -DUSE_LIBRETRO_VFS -DHAVE_OPLL_CORE -DUSE_PER_SOUND_CHANNELS_CONFIG $(INCFLAGS) -DMAXROMSIZE=16777216

ifeq ($(TARGET_ARCH),arm)
  COREFLAGS += -D_ARM_ASSEM_
endif

GIT_VERSION := " $(shell git rev-parse --short HEAD || echo unknown)"
ifneq ($(GIT_VERSION)," unknown")
  COREFLAGS += -DGIT_VERSION=\"$(GIT_VERSION)\"
endif

include $(CLEAR_VARS)
LOCAL_MODULE    := retro
LOCAL_SRC_FILES := $(SOURCES_C)
LOCAL_CFLAGS    := $(COREFLAGS)
LOCAL_LDFLAGS   := -Wl,-version-script=$(LIBRETRO_DIR)/link.T
LOCAL_ARM_MODE  := arm

ifeq ($(A35),1)
  ifeq ($(TARGET_ARCH_ABI),arm64-v8a)
    # Keep local paths out of file names and the stripped ELF build ID.
    LOCAL_CFLAGS += -ffile-prefix-map=$(abspath $(CORE_DIR))=/gpgx
    LOCAL_LDFLAGS += -Wl,--strip-all
    # NDK r27c IR profile from later sections of six gameplay replays.
    LOCAL_CFLAGS += -fprofile-use=$(LOCAL_PATH)/a35.profdata -mllvm -static-func-full-module-prefix=false
    LOCAL_CFLAGS += -flto=thin
    LOCAL_LDFLAGS += -flto=thin -Wl,--thinlto-jobs=12
  endif
endif

include $(BUILD_SHARED_LIBRARY)
