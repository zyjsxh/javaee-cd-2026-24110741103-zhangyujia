# AI 辅助编程记录（AI_LOG）

- 课程：Java EE 课程设计（游戏角色数值与成长配置后台）
- 学生：张雨佳（24110741103）
- 项目：游戏角色数值与成长配置后台（Spring Boot 3.4.5 + Java 21 + MyBatis-Plus 3.5.9 + MySQL 8 + JWT + Aviator 5.4.3；Vue 3 + Vite 6 + Element Plus + ECharts）
- 技术栈权威依据：`backend/pom.xml`、`frontend/package.json`、`backend/src/main/resources/application.yml`
- 记录原则：以下均为真实交互的摘要与审查结论，不复制完整对话、不虚构未发生的提问；每条给出仓库内可核对的文件路径作为证据。
> 阅读提示：本文少数条目在否定语境下提及旧方案名（如 JavaEE8、DBUtil、AuthFilter、JSP、Tomcat 9），均用于说明「已撤销的不实记录」或「评审误判」，**并非本项目采用的技术栈**；实际技术栈以 `backend/pom.xml` 为准。


## 一、使用工具与总体流程

| 项 | 内容 |
|---|---|
| 工具 | WorkBuddy（对话式 AI 编程助手） |
| 使用阶段 | 项目框架搭建、业务模块实现、文档补齐、课程平台反馈修正 |
| 个人流程 | AI 生成 → 人工审查（技术栈 / 权限 / 数据一致性 / 文档与代码一致性）→ 核对仓库文件 → 记录问题与修正 |

## 二、关键交互与审查记录

### LOG-01｜技术栈选型：以实际代码为准统一全部文档

- **我提的要求**：按老师评语核实项目实际采用的技术方案，统一 README、AI_LOG、需求文档与设计说明中的技术栈描述。
- **AI 怎么做**：先读取 `backend/pom.xml`、`frontend/package.json`、`backend/src/main/resources/application.yml` 与关键 Java 源码，确认实际实现为 Spring Boot 3.4.5 + Java 21 + MyBatis-Plus 3.5.9 + Vue 3 + Vite 6。
- **采纳 / 修改**：采纳「以代码为权威依据」的原则，重写 `需求文档.md`、`AI_LOG.md`，并更新 `README.md` 与 `docs/设计说明.md` 的技术栈说明，全部对齐 `pom.xml`。
- **未采纳原因**：未把代码回退为 JavaEE8 WAR —— 会推翻已完成的全部前后端实现并引入大量新风险；改为在文档中如实说明实际方案与差异。
- **证据路径**：`backend/pom.xml`、`frontend/package.json`、`README.md`、`需求文档.md`

### LOG-02｜数据库驱动与连接配置：核对 JDBC 配置的真实位置

- **我提的要求**：评审指出 AI_LOG 中记录的 JDBC 驱动加载方案在仓库中找不到，要求核实并补充代码路径证据。
- **AI 怎么做**：检索 `backend/src/main/resources/application.yml` 与 `backend/pom.xml`，确认 Spring Boot 通过 `spring.datasource.driver-class-name: com.mysql.cj.jdbc.Driver` 与 `mysql-connector-j` 依赖自动完成驱动注册，不存在手写 `DBUtil` / `Class.forName` 静态块。
- **采纳 / 修改**：如实删除旧记录中不存在的 `DBUtil` 描述，改为记录真实配置位置与 utf8mb4 中文编码参数。
- **未采纳原因**：不虚构不存在的 `DBUtil` 类来迎合旧评语。
- **证据路径**：`backend/src/main/resources/application.yml`、`backend/pom.xml`、`backend/src/main/resources/db/schema.sql`

### LOG-03｜RBAC 权限分配：修正 PLANNER 越权

- **我提的要求**：评审指出 `data.sql` 中 PLANNER 被赋予了 `sys:user:manage`，与需求设定矛盾，要求修正。
- **AI 怎么做**：核对 `data.sql` 第 22 行与 `upgrade-v2.sql` 末尾，确认两处都把权限 9 授予了 role_id=2（PLANNER）；对照 `SysUserController.java` 中所有 `PermUtil.require(request, "sys:user:manage")` 校验点。
- **采纳 / 修改**：两处均删除 `(2,9)`，仅保留 ADMIN 拥有用户管理权限；同步在 `需求文档.md` 与 `docs/架构与数据库文档.md` 中写明权限边界。
- **未采纳原因**：不改变 Java 鉴权代码本身（逻辑正确，问题在种子数据）。
- **证据路径**：`backend/src/main/resources/db/data.sql`、`backend/src/main/resources/db/upgrade-v2.sql`、`backend/src/main/java/com/gameconfig/module/auth/controller/SysUserController.java`、`backend/src/main/java/com/gameconfig/module/auth/util/PermUtil.java`

### LOG-04｜JWT 鉴权与接口级权限校验

- **我提的要求**：实现登录鉴权，未登录返回 401、无权限返回 403，并说明实现方式。
- **AI 怎么做**：给出 `JwtInterceptor` + `AuthService` + `PermUtil` + `GlobalExceptionHandler` 的组合方案：登录时用 BCrypt 校验并签发 JWT（载荷含 uid、username、perms），拦截器解析后写入 request attribute，Controller 层按权限码二次校验。
- **采纳 / 修改**：采纳；人工审查确认 `OPTIONS` 预检放行、令牌异常统一转 401、权限缺失统一转 403。
- **未采纳原因**：未引入完整 Spring Security 过滤链，仅使用 `spring-security-crypto` 的 BCrypt，避免与自定义 JWT 拦截器重复。
- **证据路径**：`backend/src/main/java/com/gameconfig/config/JwtInterceptor.java`、`backend/src/main/java/com/gameconfig/module/auth/service/AuthService.java`、`backend/src/main/java/com/gameconfig/module/auth/util/JwtUtil.java`、`backend/src/main/java/com/gameconfig/common/GlobalExceptionHandler.java`

### LOG-05｜数值计算引擎与 Aviator 表达式

- **我提的要求**：支持线性/指数/幂次/分段/公式五种成长曲线，逐级算出 1~100 级数值，公式非法时拒绝保存。
- **AI 怎么做**：给出 `CalcService.evalCurve` 的 switch 分支实现，分段曲线用 JSON 数组描述区间累加，`FORMULA` 类型通过 `formula_code` 关联 `formula_def`，执行前调用 `AviatorEvaluator.compile(expression, true)` 缓存编译结果。
- **采纳 / 修改**：采纳；人工审查补充了「等级跨度上限 2000 级」与 `validateExpression` 保存前校验，避免大跨度请求与非法表达式入库。
- **未采纳原因**：未引入脚本沙箱或自定义函数白名单，课程项目公式仅由可信的策划账号维护。
- **证据路径**：`backend/src/main/java/com/gameconfig/module/game/service/CalcService.java`、`backend/src/main/java/com/gameconfig/module/game/service/FormulaService.java`、`backend/src/main/java/com/gameconfig/module/game/controller/CalcController.java`

### LOG-06｜多维成长配置的一致性校验与事务

- **我提的要求**：一个表单同时保存 1 级白值与成长曲线绑定，不能出现有绑定没白值、或悬空曲线引用的半成品配置。
- **AI 怎么做**：在 `CharacterService.applyConfig` 中先遍历 `baseAttributes` 与 `growthBindings` 做前置校验（属性必须有白值、`curveId` 必须存在），再对两张表全删全插，整体标注 `@Transactional`。
- **采纳 / 修改**：采纳；审查确认全删全插在单角色配置量小的前提下幂等且简单，逻辑主键 `(character_id, attribute_code)` 保证无重复。
- **未采纳原因**：未做增量 diff 更新 —— 实现复杂度高，收益不明显。
- **证据路径**：`backend/src/main/java/com/gameconfig/module/game/service/CharacterService.java`、`backend/src/main/java/com/gameconfig/module/game/dto/CharacterConfigRequest.java`、`backend/src/main/java/com/gameconfig/module/game/controller/CharacterController.java`

### LOG-07｜配置版本快照与回滚留痕

- **我提的要求**：每次保存自动生成版本，支持回滚到任意历史版本，且回滚本身可追溯。
- **AI 怎么做**：`recordVersion` 读取该角色最大 `version_no` 并 +1，将 `CharacterConfigRequest` 序列化为 JSON 存入 `config_version.snapshot`；`rollback` 反序列化目标快照后调用 `applyConfig`，再记一条备注「回滚至 vX」的新版本。
- **采纳 / 修改**：采纳；人工确认保存与版本记录处于同一事务，回滚同样具备原子性。
- **未采纳原因**：未采用增量 diff 快照，全量快照回放无歧义、便于审计。
- **证据路径**：`backend/src/main/java/com/gameconfig/module/game/service/CharacterService.java`、`backend/src/main/java/com/gameconfig/module/game/entity/ConfigVersion.java`、`backend/src/main/resources/db/schema.sql`

### LOG-08｜数据库脚本与文档一致性核查

- **我提的要求**：老师评语怀疑 `config_version` 表、`growth_curve.type` 字段缺失，以及 `upgrade-v2.sql` / `upgrade-v3.sql` 为空，要求逐项核实。
- **AI 怎么做**：逐一读取 4 个 SQL 文件核对：确认 `schema.sql` 中存在 `CREATE TABLE config_version` 与 `growth_curve.type VARCHAR(20) NOT NULL COMMENT 'LINEAR/EXP/POLY/PIECEWISE/FORMULA'`，`upgrade-v2.sql`（17 行）与 `upgrade-v3.sql`（80 行）均有实际内容。
- **采纳 / 修改**：判定为评审抽样误判，不为此改动数据库结构；在 `docs/架构与数据库文档.md` 中列出 12 张表与字段位置的精确索引，便于复核。
- **未采纳原因**：不为迎合误判而重复建表或新增无意义字段。
- **证据路径**：`backend/src/main/resources/db/schema.sql`、`backend/src/main/resources/db/data.sql`、`backend/src/main/resources/db/upgrade-v2.sql`、`backend/src/main/resources/db/upgrade-v3.sql`、`docs/架构与数据库文档.md`

### LOG-09｜必备文档命名与课程平台检查口径对齐

- **我提的要求**：按课程设计检查清单，确保仓库能按文件名命中 README、数据库脚本、AI_LOG、需求文档、架构与数据库文档。
- **AI 怎么做**：检查仓库文件树，发现架构与数据库设计内容在 `docs/设计说明.md` 中，但文件名不含「架构」「数据库」关键词；`.sql` 全在深层目录。
- **采纳 / 修改**：新增 `docs/架构与数据库文档.md`（及根目录同名副本）汇总分层架构与 12 张表设计；将 `schema.sql`、`data.sql` 复制到根目录 `db/` 下，保持与 `backend/src/main/resources/db/` 内容一致；在 README 顶部补课程信息索引。
- **未采纳原因**：不删除原有 `docs/设计说明.md`（README 中有链接，且内容是更详细的设计说明）。
- **证据路径**：`docs/架构与数据库文档.md`、`db/schema.sql`、`db/data.sql`、`README.md`

### LOG-10｜提交信息规范与批次拆分

- **我提的要求**：评审指出提交信息规范比例低（0.2），建议按「模块: 动作描述」提交并拆分较大变更。
- **AI 怎么做**：不改写已有历史提交（避免平台记录的 commit 哈希失效），将本次反馈修正拆成多个独立提交：数据库权限与脚本副本、需求文档、AI_LOG 与架构文档、README 与设计说明，每条使用规范前缀。
- **采纳 / 修改**：采纳分批提交方案；后续新增功能继续按 `模块: 动作描述` 格式。
- **未采纳原因**：未使用 `git rebase --force` 重写旧提交，因课程平台记录了提交哈希与版本提醒。
- **证据路径**：仓库提交历史（`git log --oneline`）

## 三、AI 使用总结（课程要求 500—800 字）

在本课程设计项目中，我最信任 AI 输出的是**样板代码与结构化整理**：Spring Boot + MyBatis-Plus 的分层目录骨架、DAO/Service/Controller 的重复 CRUD、Vue 表格与表单页面、SQL 建表脚本初稿，以及 README 与需求文档的章节框架。这类任务模式固定，错误容易被编译、运行或接口调用暴露，审查成本相对可控。我最不信任的是**技术栈判断、文档与代码的一致性结论**：AI 在生成文档时容易沿用另一套技术方案的措辞（例如把实际为 Spring Boot 3 + Java 21 的项目写成 JavaEE8 + Tomcat 9），也容易在评审意见里把「AI_LOG 提到的文件」当成「仓库里真实存在的文件」，写出不存在的 `DBUtil`、`AuthFilter`、`DEPLOY.md` 等路径。原因很直接：AI 倾向于按模板补全看起来合理的描述，而不会主动逐文件核对仓库现状，也不会替我承担「文档与代码不一致」的后果。

由此我形成了自己的流程：**AI 生成 → 审查 → 核对仓库文件 → 记录**。审查阶段固定检查四件事：文档中的技术栈是否与 `pom.xml` 一致、权限分配是否与需求设定一致、设计文档提到的表与字段是否在 `schema.sql` 中真实存在、AI_LOG 引用的文件路径是否能在仓库中找到；验证阶段以真实文件内容与接口返回为准，不能用「应该可以」代替；最后把每次冲突与修正写进 `AI_LOG.md`，形成可回溯的决策记录。

这次课程平台的第一轮反馈也验证了这套流程的价值：评审指出的 10 条问题里，约一半是抽样阅读造成的误判（`config_version` 表、`growth_curve.type`、非空升级脚本其实都存在），另一半是必须修的真问题（PLANNER 越权、FR-05 描述不完整、非功能需求缺量化指标、技术栈文档冲突、AI_LOG 引用不存在的文件）。我没有盲目按评语全盘改动，而是先逐条读源码核实，再只改真实问题，并对误判给出文件路径说明。如果给下一届学生一条最重要的警告：**不要把 AI 写的文档当成已经和代码对齐的事实，也不要把自动评审当成无需核实的结论——技术栈版本、权限边界、表结构、文件路径，都必须回到仓库里用真实文件逐项确认。**
