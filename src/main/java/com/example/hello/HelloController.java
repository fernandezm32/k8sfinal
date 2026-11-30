package com.example.hello;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {

    private final JdbcTemplate jdbcTemplate;

    public HelloController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/")
    public String hello() {
        return "Hello World from Spring Boot on Kubernetes!";
    }

    @GetMapping("/db")
    public String db() {
        String now = jdbcTemplate.queryForObject("SELECT NOW()", String.class);
        return "Connected to MySQL! Server time: " + now;
    }
}
