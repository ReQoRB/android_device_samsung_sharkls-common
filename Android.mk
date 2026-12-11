LOCAL_PATH := $(call my-dir)
SHARKLS_COMMON_PATH := $(LOCAL_PATH)

ifeq ($(TARGET_DEVICE),j3x3g)
include $(SHARKLS_COMMON_PATH)/ril/libsecnativefeature/Android.mk
endif
