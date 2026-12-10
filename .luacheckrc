-- luacheck 配置 (https://github.com/lunarmodules/luacheck)
--
-- 本插件直接调用暴雪 API (C_Item / Enum / 各类全局 UI 函数), 这些名字无法穷举,
-- 所以关掉"未定义全局"这类检查; 保留的检查主要用来兜住语法错误、不可达代码等问题.

std = "lua51"
max_line_length = false   -- 部分行带对齐注释, 不限制长度
unused = false            -- 大量 API 返回值用 _ 占位或只读一次
unused_args = false
self = false

ignore = {
    "1", -- 全局变量相关 (111/112/113/143): 依赖暴雪 API, 无法枚举
    "2", -- 未使用的变量/参数
    "3", -- 赋值后从未读取的变量
    "4", -- 变量遮蔽 (大量 if/for 里的同名局部变量属于正常写法)
    "6", -- 行格式 (行尾空格、缩进等, 交给编辑器)
}
