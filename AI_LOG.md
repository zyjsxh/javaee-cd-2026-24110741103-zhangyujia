# AI 辅助编程记录（AI_LOG）

- 课程：Java EE（全课程统一基线 JavaEE8 `javax.*` + Tomcat 9 + JDK 8/11 + Maven + MySQL 8）
- 学生：张雨佳（24110741103）
- 项目：游戏角色数值与成长配置后台
- 记录范围：实验四 ~ 实验八（实验一至三按课程纪律纯手工完成，未使用 AI 编程助手）
- 记录原则：以下均为真实交互的摘要与审查结论，不复制完整对话，不虚构未发生的提问；对应验证证据见实验四 ~ 实验八报告及 `javaee-截图/` 归档。

## 一、使用工具与总体流程

| 项 | 内容 |
|---|---|
| 工具 | WorkBuddy（对话式 AI 编程助手） |
| 使用阶段 | 实验四正式选题与 MVP、实验五部署、实验六/七配对部署、实验八提交与总结 |
| 个人流程 | AI 生成 → 人工审查（基线/安全/数据一致性）→ 真实运行验证 → 记录问题与修正 |

## 二、关键交互与审查记录

### LOG-01｜实验四：AI 建议的技术栈与课程基线冲突

- **任务**：根据自选项目意向生成初始框架。
- **AI 输出**：给出 Spring Boot 3.4 + Java 21 + `jakarta.*` + MyBatis-Plus + Vue 3 前后端分离方案（即最初 `D:/game-config-admin` 原型）。
- **人工审查发现**：课程要求写死 JavaEE8 `javax.*` + Tomcat 9 + JDK 8/11，禁止 `jakarta.*` 与 Tomcat 10+；Spring Boot 3 与基线直接冲突。
- **处理**：拒绝该方案，回退为 JavaEE8 WAR 工程：`javax.servlet.*`、JSP + JSTL + EL、JDBC（`PreparedStatement`）、Maven `war` 打包、Tomcat 9.0.85、JDK 11。
- **验证**：`mvn clean package` 生成 `game-config-admin.war`，Tomcat 9 部署成功；全仓库 `grep -r jakarta` 无输出。
- **证据**：实验四报告"AI 建议与基线冲突"小节。

### LOG-02｜实验四：JDBC 驱动加载失败

- **任务**：登录与数据访问联调。
- **现象**：`No suitable driver found` / SPI 自动加载在 WAR 环境下失效。
- **AI 输出**：建议在 `DBUtil` 静态块中显式注册驱动。
- **人工审查与修正**：采纳，并加入明确异常信息便于定位：

```java
static {
    try { Class.forName("com.mysql.cj.jdbc.Driver"); }
    catch (ClassNotFoundException e) {
        throw new IllegalStateException("未找到 MySQL 驱动，请检查 WEB-INF/lib", e);
    }
}
```

- **验证**：登录与列表查询通过，`/healthz` 返回数据库版本。

### LOG-03｜实验四：BCrypt 哈希前缀不兼容

- **现象**：Python `bcrypt` 生成的 `$2b$` 哈希，服务端 jBCrypt 只识别 `$2a$`，导致演示账号无法登录。
- **处理**：将种子数据中哈希前缀统一为 `$2a$`，并用 `bcrypt.checkpw` 反向校验明文口令。
- **验证**：`admin / egubc848` 登录成功并 302 跳转。

### LOG-04｜实验四：表达式引擎选型与函数命名

- **任务**：公式管理模块选用 Aviator 表达式引擎。
- **AI 输出**：初稿使用裸 `log(x)` 表示对数。
- **人工审查发现**：Aviator 5.4.3 中不存在裸 `log`，需要使用 `math.log`；同时 6.x 要求更高 JDK，与 JDK8 兼容性目标冲突，故锁定 5.4.3。
- **处理**：公式改为 `math.log(...)`，并在保存前调用 `AviatorEvaluator.compile(expr, true)` 编译校验，表达式编译结果缓存以提升预览性能。
- **验证**："移速公式成长"等 3 条公式在线试算通过，`--data-urlencode` 修正 `+` 被当作空格的问题。

### LOG-05｜实验四/五：权限绕过与防御纵深

- **现象**：`AuthFilter` 以前缀匹配拦截，但 `/character/config` 的 POST 写操作绕过角色校验。
- **AI 输出**：仅建议在过滤器中扩充匹配规则。
- **人工审查发现**：过滤器层规则易遗漏，需在 Servlet 层补角色校验形成防御纵深。
- **处理**：在 `CharacterServlet` 中增加：

```java
if (!"/character/list".equals(path)
        && user != null && !user.hasRole("ADMIN") && !user.hasRole("PLANNER")) {
    resp.sendError(403, "只读账号无权执行写操作（需 ADMIN 或 PLANNER）");
    return;
}
```

- **验证**：VIEWER 账号读操作正常、写操作返回 403。

### LOG-06｜实验五：图表空白与种子数据错位

- **现象一**：数值预览折线图空白。
- **定位**：JSP 内层 JSTL `forEach` 误用外层 `varStatus`，导致 JS 数组缺少逗号。
- **处理**：改用内层 `es.last` 控制分隔逗号，ECharts 本地化为 `static/echarts.min.js`，避免断网失效。
- **现象二**：种子数据把 speed 属性误绑到暴击率公式。
- **处理**：新增"移速公式成长"并同步修正版本快照，保证快照与当前配置一致。
- **验证**：1~100 级折线图与明细表正常渲染。

### LOG-07｜实验五：部署配置外置与环境差异

- **任务**：按部署要求把数据库密码、连接地址、端口外置。
- **AI 输出**：`DBUtil` 支持环境变量覆盖 `db.properties`（`DB_URL` / `DB_USER` / `DB_PASS`）。
- **人工审查**：确认 `.env.example` 不含真实密码、`.gitignore` 排除 `.env`，避免凭据入库；部署时以 `DB_PASSWORD` / `DB_PASS` 环境变量传入本机 MySQL 口令。
- **验证**：MySQL 8.0.46 导入 `schema.sql` / `data.sql` 时指定 `--default-character-set=utf8mb4`，中文无乱码；12 张表、7 属性、5 曲线、3 公式全部就绪。

### LOG-08｜实验六：部署搭档项目（校园跑腿）的基线核对

- **任务**：阅读肖霄 `DEPLOY.md`，预判卡点并独立部署 `yujjxx/xiao`。
- **AI 输出**：预判 JDK 版本、Tomcat 版本、数据库脚本三处可能冲突。
- **人工审查**：实际核对 `grep -r jakarta`（无输出）、pom 目标 JDK11，预判 3 项只命中 1 项；项目文档质量高，零提问一次走通。
- **处理**：`mvn clean package` → `BUILD SUCCESS`；导入 `campus.sql`；部署 `campus.war` 到 Tomcat 9.0.85，以 `DB_PASSWORD` 环境变量传密码。
- **验证**：`zhangsan/123456` 登录成功，任务大厅 4 条任务正常渲染；留痕于 `github.com/yujjxx/xiao/issues/1`。
- **反思**：AI 对风险的预判偏保守，应先读真实 `DEPLOY.md` 与 pom 再列卡点，避免照搬模板。

### LOG-09｜实验七：配对部署反馈与加固

- **任务**：分析肖霄部署我方项目时遇到的问题（Issue #2，`github.com/yujjxx/xiao/issues/2`）。
- **真实反馈**：8080 端口冲突（改 8081 并同步前端代理）、MySQL 密码配置入口需要更明确。
- **处理**：在 `DEPLOY.md` / `docker-compose.yml` 中明确端口与密码外置方式，统一 `.env.example` 作为唯一配置入口。
- **验证**：双向部署证据闭环，实验七截图 7-1 ~ 7-4。

### LOG-10｜取证纪律：拒绝伪造截图

- **事件**：用户要求补采手机实机访问与 Docker 部署截图，但本机校园网开启 AP 隔离且未安装 Docker。
- **AI 立场**：拒绝生成模拟终端或伪造浏览器截图；改为真实运行后取证，或如实改为文字说明。
- **处理**：5-5 / 5-6 占位框改为"验证路径"与"修复前后对照"正文说明，不留假证据。
- **反思**：AI 辅助编程的底线是证据可复现，宁可如实注明环境限制，也不应输出看起来真实的假图。

## 三、AI 使用总结（课程要求 500—800 字）

在实验四至七中，我最信任 AI 输出的是**样板代码与结构化整理**：分层目录骨架、DAO/Service/Servlet 的重复 CRUD、JSP 表格渲染、README 与 SQL 初稿，这类任务模式固定、错误容易被编译和运行暴露。我最不信任的是**技术栈判断与环境兼容结论**：实验四 AI 直接给出 Spring Boot 3.4 + Java 21 + `jakarta.*` 方案，与课程写死的 JavaEE8 `javax.*` + Tomcat 9 基线完全冲突；Aviator 公式里裸 `log`、jBCrypt 只认 `$2a$`、Aviator 5 与 6 的 JDK 要求等，也都是"看起来正常、跑起来才报错"的坑。原因是 AI 倾向于使用当下最流行的技术组合，而不会自动约束到课程指定的历史基线，也不会替我承担部署环境的实际差异。

由此我形成了自己的流程：**AI 生成 → 审查 → 运行验证 → 记录**。审查阶段固定检查四件事：包名是否出现 `jakarta.*`、容器与 JDK 是否在基线内、权限校验是否有防线纵深、配置文件是否泄露口令；验证阶段必须用真实命令与真实页面输出说话，不能用"应该可以"代替；最后把每次冲突与修正写进 `AI_LOG.md`，形成可回溯的决策记录。

AI 在 JavaEE8 版本问题上给过的最典型错误建议，就是把项目迁移到 Spring Boot 3 / Jakarta EE 9+。我的识别方式是回到课程要求文档逐条对照技术基线，并用 `grep -r jakarta` 与 `mvn -v` 做机器校验，而不是凭印象判断，最终回退到 JavaEE8 WAR 工程并全程保持零 `jakarta.*` 引用。

如果给下一届学生一条最重要的警告：**不要把 AI 的输出当成"已验证的事实"，尤其是技术栈版本和部署步骤——课程基线、实际 JDK/Tomcat/MySQL 版本、权限边界，都必须由你自己用命令跑一遍确认；证据截图只能来自真实运行，绝不能让 AI 帮你"画"出来。**
