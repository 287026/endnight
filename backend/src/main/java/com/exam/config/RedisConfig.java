package com.exam.config;

import org.springframework.cache.annotation.EnableCaching;
import org.springframework.cache.concurrent.ConcurrentMapCacheManager;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.serializer.GenericJackson2JsonRedisSerializer;
import org.springframework.data.redis.serializer.StringRedisSerializer;

/**
 * 缓存配置类
 * 【本地测试临时改动】原版使用 RedisCacheManager，因本地无 Redis 服务，
 * 临时降级为 ConcurrentMapCacheManager（本地内存缓存），保证各模块接口可完整测试。
 * 生产/正式环境请还原为 RedisCacheManager（备份见 /tmp/RedisConfig.java.bak）。
 */
@Configuration
@EnableCaching
public class RedisConfig {

    /**
     * 配置缓存管理器
     * 本地测试：使用 ConcurrentMapCacheManager 本地内存缓存
     * @return 缓存管理器
     */
    @Bean
    public ConcurrentMapCacheManager cacheManager() {
        return new ConcurrentMapCacheManager();
    }

    /**
     * 配置RedisTemplate（保留，供显式使用 RedisTemplate 的代码；本地测试不触发连接）
     * @param connectionFactory Redis连接工厂
     * @return RedisTemplate
     */
    @Bean
    public RedisTemplate<String, Object> redisTemplate(RedisConnectionFactory connectionFactory) {
        RedisTemplate<String, Object> template = new RedisTemplate<>();
        template.setConnectionFactory(connectionFactory);
        template.setKeySerializer(new StringRedisSerializer());
        template.setValueSerializer(new GenericJackson2JsonRedisSerializer());
        template.setHashKeySerializer(new StringRedisSerializer());
        template.setHashValueSerializer(new GenericJackson2JsonRedisSerializer());
        template.afterPropertiesSet();
        return template;
    }
}