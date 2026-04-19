# 计算规则

## 1. 目标

这份文档定义 MVP 阶段的核心计算逻辑。

它主要回答：

- 可退休资金怎么汇总
- 目标退休资金怎么计算
- 退休进度怎么计算
- 财务退休时间怎么预测
- 法定退休时间怎么对照

## 2. 计算顺序

建议系统按以下顺序计算：

1. 汇总资产金额
2. 计算可退休资金
3. 计算年退休支出
4. 计算目标退休资金
5. 计算退休进度
6. 预测财务退休时间
7. 计算法定退休时间
8. 输出对照结果

## 3. 可退休资金计算

### 3.1 快速录入模式

如果用户只完成了 onboarding 快速录入，则：

**可退休资金 = 银行储蓄 + 股票和基金 + 其他可快速变现资金**

对应字段：

- `quick_cash_savings`
- `quick_investments`
- `quick_other_liquid_assets`

空值处理：

- 空值按 `0` 处理

### 3.2 详细录入模式

如果用户已经进入资金录入页并填写明细，则优先使用详细录入结果。

**推荐计入合计 = 所有推荐计入字段之和**

即：

`checking_balance + time_deposit_balance + money_market_fund_balance + stock_account_balance + etf_balance + public_fund_balance + bond_fund_balance + broker_cash_balance`

**谨慎计入合计 = 所有谨慎计入字段之和**

即：

`pension_account_balance + policy_cash_value + restricted_account_balance`

MVP 默认只展示这部分金额，不纳入退休进度计算，但用户可以手动切换“计入/不计入”。

**可退休资金 = 所有“计入开关 = 计入”的资产金额之和**

其中：

- 推荐计入项默认“计入”
- 谨慎计入项默认“不计入”
- 默认不计入项默认“不计入”
- 用户可在资金录入页手动覆盖默认状态

默认不计入字段：

- `real_estate_value`
- `long_term_insurance_value`
- `private_equity_value`

这些字段只记录，不参与可退休资金计算。

### 3.3 自定义资产处理

用户新增自定义资产时，按 `custom_asset_inclusion_type` 处理：

- `recommended`：计入推荐合计
- `cautious`：计入谨慎合计，但 MVP 默认不进入退休结果
- `excluded`：不参与计算

## 4. 年退休支出计算

**年退休支出 = 退休后月支出 x 12**

对应字段：

- 输入字段：`monthly_retirement_spending`
- 输出字段：`annual_retirement_spending`

空值处理：

- 如果月支出为空，则无法计算后续目标退休资金

## 5. 目标退休资金计算

**目标退休资金 = 年退休支出 / 退休年支取比例**

对应字段：

- `annual_retirement_spending`
- `retirement_withdrawal_rate`
- `retirement_target_amount`

默认值：

- `retirement_withdrawal_rate = 4%`

示例：

- 月支出 `12,000`
- 年支出 `144,000`
- 退休年支取比例 `4%`
- 目标退休资金 `144,000 / 0.04 = 3,600,000`

边界处理：

- 如果退休年支取比例小于或等于 `0`，则结果无效
- 如果比例异常偏低或偏高，应提示用户，但仍可计算

## 6. 退休进度计算

**退休进度 = 可退休资金 / 目标退休资金**

对应字段：

- `retirement_available_assets`
- `retirement_target_amount`
- `retirement_progress_ratio`

展示规则：

- 默认转成百分比展示
- 若结果大于 `100%`，前端可显示为 `100%+`

边界处理：

- 如果目标退休资金为空或为 `0`，则退休进度不可计算

## 7. 财务退休时间预测

### 8.1 目标

财务退休时间是指：

**资产在未来首次达到或超过目标退休资金的时间点**

### 8.2 输入字段

- `retirement_available_assets`
- `monthly_new_contribution`
- `retirement_target_amount`
- `current_age`

### 8.3 MVP 预测方式

MVP 建议采用按月递推的方式预测，第一版先不考虑投资收益。

即从当前月开始，循环计算未来资产余额，直到达到目标退休资金。

### 8.4 月度递推公式

设：

- 当前资产为 `A`
- 每月退休储备为 `C`

则每月更新公式为：

**下月资产 = 本月资产 + C**

当资产首次大于或等于目标退休资金时：

- 输出 `financial_retirement_year`
- 输出 `financial_retirement_age`
- 输出 `years_to_financial_retirement`
- 输出 `months_to_financial_retirement`

### 8.5 特殊情况

如果当前可退休资金已经大于或等于目标退休资金：

- 财务退休时间 = 当前时间
- 财务退休年龄 = 当前年龄
- 距离财务退休 = `0`

如果每月退休储备为 `0`，且当前可退休资金又未达到目标：

- 财务退休时间可标记为“无法在可预测期内达到”

### 8.6 预测上限

MVP 建议设置一个预测上限，例如：

- 最多预测 `100` 年
- 或最多递推 `1200` 个月

超过上限仍未达到目标，则返回：

- `financial_retirement_year = null`
- 并提示用户当前条件下难以达到

## 8. 法定退休时间计算

### 9.1 目标

法定退休时间用于与财务退休时间做对照。

### 9.2 计算方式

MVP 采用统一规则：

- 男性：`60` 岁
- 女性：`55` 岁

先根据 `gender` 计算法定退休年龄：

- 如果 `gender = male`，则 `statutory_retirement_age = 60`
- 如果 `gender = female`，则 `statutory_retirement_age = 55`

然后：

**法定退休年份 = 当前年份 + (法定退休年龄 - 当前年龄)**

对应字段：

- `current_age`
- `gender`
- `statutory_retirement_age`
- `statutory_retirement_year`

## 9. 财务退休与法定退休对照

### 10.1 核心判断

**是否早于法定退休 = 财务退休时间 <= 法定退休时间**

对应字段：

- `financial_retirement_year`
- `statutory_retirement_year`
- `retire_before_statutory`

### 10.2 展示状态

建议分为 3 档：

- 早于法定退休：有机会提前退休
- 接近法定退休：接近正常退休节奏
- 晚于法定退休：可能需要工作到法定退休年龄之后

“接近”可由产品定义阈值，例如：

- 财务退休时间与法定退休时间差在 `±2` 年内

## 10. 首页变化字段计算

### 11.1 月度进度变化

**月度进度变化 = 本次退休进度 - 上次退休进度**

字段：

- `progress_change_monthly`

### 11.2 月度新增投入贡献

字段：

- `contribution_gain_monthly`

MVP 可先采用简化规则：

- 记录最近一个月用户新增投入的总额

### 10.3 财务退休时间变化

字段：

- `financial_retirement_timeline_delta`

计算方式：

- 本次财务退休月数 - 上次财务退休月数

若结果为负：

- 表示提前

若结果为正：

- 表示推迟

## 11. 空值和默认值规则

统一建议：

- 资产类空值按 `0` 处理
- 每月退休储备空值按 `0` 处理
- 退休年支取比例空值按默认 `4%`
- 月支出为空时，不计算目标退休资金与退休进度

## 12. MVP 实现建议

为了先做出来，MVP 可优先实现以下最小链路：

1. 快速录入资产
2. 计算可退休资金
3. 计算目标退休资金
4. 计算退休进度
5. 按月递推财务退休时间
6. 对照法定退休时间

先不要在 MVP 阶段做：

- 复杂税费折算
- 通胀调整
- 多阶段收益模型
- 多账户历史回测

## 13. 一句话结论

MVP 的计算核心可以概括为：

**先把用户录入的账户金额汇总成可退休资金，再用退休年支取比例算出目标金额，最后结合每月退休储备，递推预测何时达到财务退休，并与法定退休时间做对照。**
