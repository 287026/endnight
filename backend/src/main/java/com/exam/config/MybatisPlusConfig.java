package com.exam.config;

import com.baomidou.mybatisplus.annotation.DbType;
import com.baomidou.mybatisplus.extension.plugins.MybatisPlusInterceptor;
import com.baomidou.mybatisplus.extension.plugins.inner.PaginationInnerInterceptor;
import com.baomidou.mybatisplus.core.handlers.MetaObjectHandler;
import org.apache.ibatis.reflection.MetaObject;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.LocalDateTime;

/**
 * MyBatis Plus配置类
 * 配置分页插件和其他必要的配置
 */
@Configuration
public class MybatisPlusConfig {
    
    /**
     * 配置MyBatis Plus拦截器
     * 添加分页插件支持
     */
    @Bean
    public MybatisPlusInterceptor mybatisPlusInterceptor() {
        MybatisPlusInterceptor interceptor = new MybatisPlusInterceptor();
        // 添加分页插件
        interceptor.addInnerInterceptor(new PaginationInnerInterceptor(DbType.MYSQL));
        return interceptor;
    }

    /**
     * 注册 Mybatis-Plus 的 MetaObjectHandler，用于自动填充字段
     * @return MetaObjectHandler 实例
     */
    @Bean
    public MetaObjectHandler mybatisMetaObjectHandler() {
        return new MybatisMetaObjectHandler();
    }

    /**
     * 自定义的 MetaObjectHandler 实现类
     * 兼容 java.util.Date 与 java.time.LocalDateTime 两种时间字段类型
     */
    public static class MybatisMetaObjectHandler implements MetaObjectHandler {

        /**
         * 插入数据时填充 createTime 和 updateTime
         * @param metaObject MetaObject
         */
        @Override
        public void insertFill(MetaObject metaObject) {
            fillCreateTime(metaObject);
            fillUpdateTime(metaObject);
        }

        /**
         * 更新数据时填充 updateTime
         * @param metaObject MetaObject
         */
        @Override
        public void updateFill(MetaObject metaObject) {
            fillUpdateTime(metaObject);
        }

        private void fillCreateTime(MetaObject metaObject) {
            Object fieldVal = getFieldValByName("createTime", metaObject);
            if (fieldVal != null) {
                return; // 已有值则不覆盖
            }
            Class<?> type = metaObject.getGetterType("createTime");
            if (type == null) {
                return;
            }
            if (java.util.Date.class.isAssignableFrom(type)) {
                setFieldValByName("createTime", new java.util.Date(), metaObject);
            } else if (LocalDateTime.class.isAssignableFrom(type)) {
                setFieldValByName("createTime", LocalDateTime.now(), metaObject);
            }
        }

        private void fillUpdateTime(MetaObject metaObject) {
            Object fieldVal = getFieldValByName("updateTime", metaObject);
            if (fieldVal != null) {
                return; // 已有值则不覆盖
            }
            Class<?> type = metaObject.getGetterType("updateTime");
            if (type == null) {
                return;
            }
            if (java.util.Date.class.isAssignableFrom(type)) {
                setFieldValByName("updateTime", new java.util.Date(), metaObject);
            } else if (LocalDateTime.class.isAssignableFrom(type)) {
                setFieldValByName("updateTime", LocalDateTime.now(), metaObject);
            }
        }
    }
} 