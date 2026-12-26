SRC_NAME=libvorbis-1.3.7
SRC_URL=https://downloads.xiph.org/releases/vorbis/$(SRC_NAME).tar.xz

COPTS := $(if $(CONFIG_CC_OPTIMIZE_FOR_SIZE),-Os,-O2)
EXTRA_FLAGS := -ffunction-sections -fdata-sections

CFLAGS   := $(COPTS) $(filter-out -O%, $(CFLAGS)) $(EXTRA_FLAGS)
CXXFLAGS := $(COPTS) $(filter-out -O%, $(CXXFLAGS)) $(EXTRA_FLAGS)
LDFLAGS  += -Wl,--gc-sections

all: download_test extract_test config_test

	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

download_test:
	( if [ ! -f $(SRC_NAME).tar.xz ]; then \
		wget -t5 --timeout=20 --no-check-certificate -O $(SRC_NAME).tar.xz $(SRC_URL); \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xJf $(SRC_NAME).tar.xz ; \
		if [ -d "$(shell pwd)"/patches ]; then \
			find "$(shell pwd)"/patches -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		make configure && touch config_done; \
	fi ) 

configure:
	( cd $(SRC_NAME) ; \
	./configure \
		--prefix= \
		--enable-static \
		--disable-shared \
		--with-ogg-libraries=$(DESTDIR)/lib \
		--disable-oggtest \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \
	rm -f config_done

install:
	$(MAKE) -C $(SRC_NAME) install DESTDIR=$(STAGEDIR)

romfs:
