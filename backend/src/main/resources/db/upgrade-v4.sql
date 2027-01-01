-- ============================================
-- v4 升级脚本：曲线删除接口权限校验加固
-- 1) 新增 curve:delete 权限码（id=10）
-- 2) ADMIN / PLANNER 授予该权限，VIEWER 只读不授予
-- 3) 对齐 CurveController.delete() 中的 PermUtil.require(request, "curve:delete")
-- ============================================
USE game_config;

INSERT INTO sys_permission (id, code, name) VALUES (10, 'curve:delete', '曲线删除')
ON DUPLICATE KEY UPDATE code = VALUES(code), name = VALUES(name);

INSERT IGNORE INTO sys_role_permission (role_id, permission_id) VALUES (1, 10), (2, 10);

-- 只读演示账号：viewer / admin123，用于现场演示接口级 403 权限拦截
INSERT INTO sys_user (id, username, password, nickname) VALUES
 (2, 'viewer', '$2a$10$4GlogLgUFXWxvW5E.dc1cOrxa6/2.eovgv.yLuyI5afIfeHRXmhDW', '只读用户')
ON DUPLICATE KEY UPDATE username = VALUES(username);
INSERT INTO sys_user_role (user_id, role_id)
SELECT 2, 3 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM sys_user_role WHERE user_id = 2 AND role_id = 3);
