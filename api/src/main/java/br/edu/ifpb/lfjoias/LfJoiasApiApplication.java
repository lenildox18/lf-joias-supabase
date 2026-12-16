package br.edu.ifpb.lfjoias;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class LfJoiasApiApplication {

    public static void main(String[] args) {
        SpringApplication.run(LfJoiasApiApplication.class, args);
    }
}
