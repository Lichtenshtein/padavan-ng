# https://www.zerotier.com

SRC_VER = 1.16.2
SRC_NAME = ZeroTierOne-$(SRC_VER)
SRC_URL = https://github.com/zerotier/ZeroTierOne/archive/refs/tags/$(SRC_VER).tar.gz

COPTS := $(if $(CONFIG_CC_OPTIMIZE_FOR_SIZE),-Os,-O2)
EXTRA_FLAGS := -ffunction-sections -fdata-sections -fvisibility=hidden $(if $(CONFIG_IPV6),-DCONFIG_IPV6,)

CFLAGS   := $(COPTS) $(filter-out -O%, $(CFLAGS)) $(EXTRA_FLAGS)
CXXFLAGS := $(COPTS) $(filter-out -O%, $(CXXFLAGS)) $(EXTRA_FLAGS)
LDFLAGS  += -Wl,--gc-sections

all: download_test extract_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME) \
		ZT_EMBEDDED=1 \
		ZT_SSO_SUPPORTED=0 \
		ZT_NONFREE=0 \
		DEFS="" \
		OSTYPE="Linux"

download_test:
	( if [ ! -f $(SRC_NAME).tar.gz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.gz $(SRC_URL) || rm -f $(SRC_NAME).tar.gz; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xzf $(SRC_NAME).tar.gz; \
		if [ -d "$(shell pwd)"/patches ]; then \
			find "$(shell pwd)"/patches -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \

romfs:
	$(ROMFSINST) $(SRC_NAME)/zerotier-one /usr/sbin/zerotier-one
	$(ROMFSINST) -s zerotier-one /usr/sbin/zerotier-cli
	$(ROMFSINST) -s zerotier-one /usr/sbin/zerotier-idtool
	$(ROMFSINST) -p +x /usr/bin/zerotier.sh
