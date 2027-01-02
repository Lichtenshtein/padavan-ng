# https://github.com/zlib-ng/zlib-ng

COMMIT_HASH = 5d005c59dd782ac503a032aec2eba4c196dd1756
SRC_NAME = zlib-ng-$(COMMIT_HASH)
SRC_ARCHIVE = $(SRC_NAME).tar.gz
SRC_URL = https://github.com/zlib-ng/zlib-ng/archive/$(COMMIT_HASH).tar.gz

COPTS := $(if $(CONFIG_CC_OPTIMIZE_FOR_SIZE),-Os,-O2)
CFLAGS   := $(COPTS) $(filter-out -O%, $(CFLAGS))
CXXFLAGS := $(COPTS) $(filter-out -O%, $(CXXFLAGS))

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)/build

download_test:
	( if [ ! -f $(SRC_ARCHIVE) ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_ARCHIVE) $(SRC_URL) \
			|| rm -f $(SRC_ARCHIVE); \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xzf $(SRC_ARCHIVE); \
		if [ -d patches ] && ls patches/*.patch >/dev/null 2>&1; then \
			cat patches/*.patch | patch -d $(SRC_NAME) -r - -N -p1; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure && touch config_done; \
	fi )

configure:
	( mkdir -p $(SRC_NAME)/build && cd $(SRC_NAME)/build ; \
	cmake -DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX= \
		-DCMAKE_TOOLCHAIN_FILE=$(ROOTDIR)/include/cross-mipsel-linux.cmake \
		-DCMAKE_POSITION_INDEPENDENT_CODE=ON \
		-DBUILD_SHARED_LIBS=ON \
		-DZLIB_COMPAT=ON \
		-DZLIB_ALIASES=ON \
		-DBUILD_TESTING=OFF \
		-DWITH_GTEST=OFF \
		-DWITH_BENCHMARKS=OFF \
		-DINSTALL_UTILS=OFF \
		-DWITH_NEW_STRATEGIES=ON \
		-DWITH_CRC32_CHORBA=ON \
		-DWITH_OPTIM=ON \
		-DWITH_NATIVE_INSTRUCTIONS=OFF \
		-DWITH_RUNTIME_CPU_DETECTION=OFF \
		.. \
	)

clean:
	if [ -d $(SRC_NAME) ]; then \
		rm -rf $(SRC_NAME)/build; \
	fi; \
	rm -f config_done

install:
	$(MAKE) -C $(SRC_NAME)/build install DESTDIR=$(STAGEDIR)

romfs:
	cp -fP $(DESTDIR)/lib/libz.so* $(ROMFSDIR)/lib
