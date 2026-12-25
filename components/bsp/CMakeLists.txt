set(bsp_srcs
    "src/bsp.c"
    "src/bsp_display.c"
    "src/bsp_backlight.c"
    "src/bsp_key.c"
)

# I2C 总线由触摸与音频共用，任一开启时都需要。
if(CONFIG_BSP_ENABLE_I2C_BUS)
    list(APPEND bsp_srcs "src/bsp_i2c.c")
endif()

# 可选子系统按配置参与编译：关闭时不编译不链接，打开时同样接受编译检查。
if(CONFIG_BSP_ENABLE_TOUCH)
    list(APPEND bsp_srcs "src/bsp_touch.c")
endif()

if(CONFIG_BSP_ENABLE_RGB)
    list(APPEND bsp_srcs "src/bsp_rgb.c")
endif()

if(CONFIG_BSP_ENABLE_AUDIO)
    list(APPEND bsp_srcs "src/bsp_audio.c")
endif()

if(CONFIG_BSP_ENABLE_BATTERY)
    list(APPEND bsp_srcs "src/bsp_battery.c")
endif()

if(CONFIG_BSP_ENABLE_SDCARD)
    list(APPEND bsp_srcs "src/bsp_sdcard.c")
endif()

idf_component_register(
    SRCS ${bsp_srcs}
    INCLUDE_DIRS "include"
    PRIV_INCLUDE_DIRS "src"
    # 公开头只暴露 esp_err.h 与 driver/i2c_master.h；其余依赖仅实现使用。
    # 依赖列表不按 Kconfig 条件化：IDF 第一遍收集依赖时尚未加载 Kconfig，
    # 条件化的 REQUIRES/PRIV_REQUIRES 会静默丢失。
    REQUIRES esp_driver_i2c
    PRIV_REQUIRES
        esp_lcd
        esp_driver_gpio
        esp_driver_spi
        esp_driver_ledc
        esp_driver_i2s
        esp_driver_sdmmc
        sdmmc
        fatfs
        esp_adc
)
