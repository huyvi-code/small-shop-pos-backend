package com.shoppos;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * Entry point cho Hệ thống quản lý bán hàng cửa hàng nhỏ (Modular Monolith + 3-Layer).
 */
@SpringBootApplication
@EnableScheduling
public class SmallShopPosApplication {

    public static void main(String[] args) {
        SpringApplication.run(SmallShopPosApplication.class, args);
    }
}
