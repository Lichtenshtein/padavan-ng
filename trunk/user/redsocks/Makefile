# https://github.com/semigodking/redsocks
# https://github.com/kenzok8/redsocks

SRC_VER = 0.73.3
SRC_NAME = redsocks-release-$(SRC_VER)
SRC_URL = https://github.com/kenzok8/redsocks/archive/refs/tags/release-$(SRC_VER).tar.gz

COPTS := $(if $(CONFIG_CC_OPTIMIZE_FOR_SIZE),-Os,-O2)
EXTRA_FLAGS := -ffunction-sections -fdata-sections -fvisibility=hidden

CFLAGS   := $(COPTS) $(filter-out -O%, $(CFLAGS)) $(EXTRA_FLAGS)
CXXFLAGS := $(COPTS) $(filter-out -O%, $(CXXFLAGS)) $(EXTRA_FLAGS)
LDFLAGS  += -Wl,--gc-sections

OPTIONS  = DISABLE_SHADOWSOCKS=1
#OPTIONS += ENABLE_HTTPS_PROXY=1

all: download_test extract_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME) $(OPTIONS)

download_test:
	( if [ ! -f $(SRC_NAME).tar.gz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.gz $(SRC_URL) || rm -f $(SRC_NAME).tar.gz; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xf $(SRC_NAME).tar.gz ; \
	fi )

clean:
	( if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) clean ; \
	fi )

romfs:
	$(ROMFSINST) $(SRC_NAME)/redsocks2 /usr/bin/redsocks2
