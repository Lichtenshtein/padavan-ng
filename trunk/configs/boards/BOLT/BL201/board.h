/* Bolt BL201 */

#define BOARD_PID		"BL201"
#define BOARD_NAME		"BL201"
#define BOARD_DESC		"Bolt BL201"
#define BOARD_VENDOR_NAME	"Askey Computer Corp"
#define BOARD_VENDOR_URL	"https://www.askey.com.tw/"
#define BOARD_MODEL_URL		"noname"
#define BOARD_BOOT_TIME		25
#define BOARD_FLASH_TIME	75
#define BOARD_GPIO_BTN_RESET	26
#define BOARD_GPIO_BTN_WPS	25
#undef  BOARD_GPIO_LED_ALL
#define BOARD_GPIO_LED_WIFI	72
#undef  BOARD_GPIO_LED_SW2G		/* soft led */
#undef  BOARD_GPIO_LED_SW5G		/* soft led */
#define BOARD_GPIO_LED_POWER	33	/* 32: red, 33: blue */
#undef  BOARD_GPIO_LED_LAN
#define BOARD_GPIO_LED_WAN	29
#undef  BOARD_GPIO_LED_USB
#define BOARD_GPIO_LED_ROUTER	32
//#define BOARD_GPIO_LED_WPS	62	// Unused, just here for reference.
#define BOARD_GPIO_PWR_USB	28
#define BOARD_GPIO_PWR_USB_ON	1	/* 1: 5V Power ON, 0: 5V Power OFF */
#define BOARD_HAS_5G_11AC	1
#define BOARD_NUM_ANT_5G_TX	2
#define BOARD_NUM_ANT_5G_RX	2
#define BOARD_NUM_ANT_2G_TX	2
#define BOARD_NUM_ANT_2G_RX	2
#define BOARD_NUM_ETH_LEDS	1
#define BOARD_NUM_ETH_EPHY	2
#define BOARD_HAS_EPHY_L1000	0
#define BOARD_HAS_EPHY_W1000	0
