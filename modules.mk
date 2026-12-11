WLAN_DRIVER_PATH := vendor/sprd/wcn/wifi/sc2331/6.0

ifeq ($(TARGET_BUILD_VARIANT),eng)
MBUILD_VAR := debug
else
MBUILD_VAR := release
endif

SPRD_MODULES:
	mkdir -p $(PRODUCT_OUT)/system/lib/modules
	$(hide) set -e; if grep -q '^CONFIG_MODULES=y' $(KERNEL_CONFIG); then \
		echo "Installing Kernel Modules"; \
		$(MAKE) $(MAKE_FLAGS) -C $(KERNEL_SRC) O=$(abspath $(KERNEL_OUT)) ARCH=$(KERNEL_ARCH) $(KERNEL_CROSS_COMPILE) LOCALVERSION="" INSTALL_MOD_STRIP=1 INSTALL_MOD_PATH=../../$(KERNEL_MODULES_INSTALL) modules_install; \
		mofile=$$(find $(KERNEL_MODULES_OUT) -type f -name modules.order); \
		mpath=$$(dirname $$mofile); \
		for f in $$(find $$mpath/kernel -type f -name '*.ko'); do \
			$(KERNEL_TOOLCHAIN_PATH)strip --strip-unneeded "$$f"; \
			mv "$$f" $(KERNEL_MODULES_OUT)/; \
			mfile=$$(basename "$$f"); \
			ln -sf /lib/modules/$$mfile $(PRODUCT_OUT)/system/lib/modules/$$mfile; \
		done; \
		rm -rf "$$mpath"; \
	fi
	$(MAKE) $(MAKE_FLAGS) -C $(WLAN_DRIVER_PATH) SPRDWL_PLATFORM=sc8830 USING_PP_CORE=2 BUILD=$(MBUILD_VAR) KDIR=$(abspath $(KERNEL_OUT)) $(KERNEL_CROSS_COMPILE) LOCALVERSION="" clean
	$(MAKE) $(MAKE_FLAGS) -C $(WLAN_DRIVER_PATH) SPRDWL_PLATFORM=sc8830 USING_PP_CORE=2 BUILD=$(MBUILD_VAR) KDIR=$(abspath $(KERNEL_OUT)) $(KERNEL_CROSS_COMPILE) LOCALVERSION=""
	$(KERNEL_TOOLCHAIN_PATH)strip --strip-unneeded $(WLAN_DRIVER_PATH)/sprdwl.ko
	mv $(WLAN_DRIVER_PATH)/sprdwl.ko $(KERNEL_MODULES_OUT)/sprdwl.ko
	ln -sf /lib/modules/sprdwl.ko $(PRODUCT_OUT)/system/lib/modules/sprdwl.ko
