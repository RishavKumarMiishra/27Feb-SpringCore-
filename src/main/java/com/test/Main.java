package com.test;

import org.springframework.context.ApplicationContext;
import org.springframework.context.support.ClassPathXmlApplicationContext;

public class Main {
    public static void main(String[] a) {
        ApplicationContext applicationContext = new ClassPathXmlApplicationContext("config.xml");
        User user = (User)applicationContext.getBean("testUser");
        System.out.println(user);

        Product product = Product.builder()
                .name("laptop")
                .build();
        System.out.println(product);
    }
}
