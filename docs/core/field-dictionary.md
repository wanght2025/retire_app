# 字段字典

## 1. 说明

这份文档用于统一 MVP 阶段的字段定义。

目标是回答这些问题：

- 字段叫什么
- 字段类型是什么
- 是否必填
- 默认值是什么
- 出现在哪些页面
- 是否参与计算

MVP 阶段字段分为 4 类：

1. 用户基础字段
2. 资产录入字段
3. 参数字段
4. 计算结果字段

## 2. 用户基础字段

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `current_age` | 当前年龄 | integer | 是 | 无 | onboarding、设置 | 是 | 用户当前年龄，单位为岁 |
| `gender` | 性别 | enum | 是 | 无 | onboarding、设置、首页首次引导 | 是 | 可选 `male`、`female`，用于计算法定退休年龄 |
| `retirement_rule_profile` | 法定退休规则档案 | enum/string | 否 | `unified_cn_rule` | 设置 | 是 | MVP 使用统一规则档案，当前不开放用户自定义规则 |
| `statutory_retirement_age` | 法定退休年龄 | number | 否 | 系统计算 | 设置、首页 | 是 | 根据统一规则计算，男性 60 岁，女性 55 岁 |
| `statutory_retirement_year` | 法定退休年份 | integer | 否 | 系统计算 | 首页 | 是 | 由当前年龄和法定退休年龄推导出的年份 |

## 3. 首次快速录入字段

这组字段用于 onboarding 的快速估算版本。

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `quick_cash_savings` | 银行储蓄 | currency | 是 | 空 | onboarding | 是 | 快速录入字段，包含活期、定期和其他银行存款 |
| `quick_investments` | 股票和基金 | currency | 是 | 空 | onboarding | 是 | 快速录入字段，包含股票、ETF、公募基金、债券基金等 |
| `quick_other_liquid_assets` | 其他可快速变现资金 | currency | 否 | 空 | onboarding | 是 | 快速录入字段，包含货币基金、券商账户现金等 |
| `monthly_retirement_spending` | 退休后月支出 | currency | 是 | 空 | onboarding、设置、模拟 | 是 | 用户退休后预计每月生活支出 |
| `monthly_new_contribution` | 每月退休储备 | currency | 否 | 0 | onboarding、设置、模拟 | 是 | 用户平均每月可持续投入到退休资金池的新钱 |

## 4. 详细资产字段

这组字段用于资金录入页，是后续更准确计算的基础。

### 4.1 推荐计入字段

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `checking_balance` | 银行活期储蓄 | currency | 否 | 空 | 资金录入 | 是 | 活期账户、工资卡、借记卡中的当前可支取余额 |
| `time_deposit_balance` | 银行定期存款 | currency | 否 | 空 | 资金录入 | 是 | 可在较短时间支取的定期存款或大额存单 |
| `money_market_fund_balance` | 货币基金 | currency | 否 | 空 | 资金录入 | 是 | 高流动货币基金类资产 |
| `stock_account_balance` | 股票账户 | currency | 否 | 空 | 资金录入 | 是 | 已上市股票当前市值 |
| `etf_balance` | ETF | currency | 否 | 空 | 资金录入 | 是 | 交易型开放式基金当前市值 |
| `public_fund_balance` | 公募基金 | currency | 否 | 空 | 资金录入 | 是 | 可正常赎回的公募基金市值 |
| `bond_fund_balance` | 债券或债券基金 | currency | 否 | 空 | 资金录入 | 是 | 债券类和债券基金类资产 |
| `broker_cash_balance` | 券商账户现金 | currency | 否 | 空 | 资金录入 | 是 | 证券账户中尚未投资的现金余额 |

### 4.2 谨慎计入字段

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `pension_account_balance` | 养老金账户 | currency | 否 | 空 | 资金录入 | 可选 | 默认不计入，用户可手动切换计入或不计入 |
| `policy_cash_value` | 保单现金价值 | currency | 否 | 空 | 资金录入 | 可选 | 默认不计入，用户可手动切换计入或不计入 |
| `restricted_account_balance` | 其他受限账户 | currency | 否 | 空 | 资金录入 | 可选 | 默认不计入，用户可手动切换计入或不计入 |

### 4.3 默认不计入字段

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `real_estate_value` | 房产 | currency | 否 | 空 | 资金录入 | 可选 | 默认不计入，用户可手动切换计入或不计入 |
| `long_term_insurance_value` | 长期保险 | currency | 否 | 空 | 资金录入 | 可选 | 默认不计入，用户可手动切换计入或不计入 |
| `private_equity_value` | 未上市股权或私募资产 | currency | 否 | 空 | 资金录入 | 可选 | 默认不计入，用户可手动切换计入或不计入 |

### 4.4 自定义资产字段

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `custom_asset_name` | 自定义资产名称 | string | 是 | 空 | 资金录入 | 否 | 用户新增资产项名称 |
| `custom_asset_amount` | 自定义资产金额 | currency | 是 | 空 | 资金录入 | 视计入口径而定 | 用户新增资产项金额 |
| `custom_asset_inclusion_type` | 自定义资产计入口径 | enum | 是 | `cautious` | 资金录入 | 是/否 | 可选 `recommended`、`cautious`、`excluded` |
| `custom_asset_note` | 自定义资产备注 | string | 否 | 空 | 资金录入 | 否 | 用户补充说明 |

## 5. 参数字段

这组字段用于影响退休目标和退休时间预测。

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `retirement_withdrawal_rate` | 退休年支取比例 | percentage | 是 | 4% | 结果说明、设置、模拟 | 是 | 系统默认参数，用于估算目标退休资金，专业上对应安全提取率 |
| `annual_retirement_spending` | 年退休支出 | currency | 否 | 系统计算 | 设置、结果页 | 是 | 由退休后月支出乘以 12 得出 |

## 6. 计算结果字段

这组字段由系统自动生成，不由用户直接录入。

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `retirement_available_assets` | 可退休资金 | currency | 否 | 系统计算 | 首页、结果页、资金录入 | 是 | 推荐计入项和被纳入结果的资产汇总后的金额；MVP 默认不纳入谨慎计入项 |
| `recommended_assets_total` | 推荐计入合计 | currency | 否 | 系统计算 | 资金录入 | 否 | 推荐计入字段合计 |
| `cautious_assets_total` | 谨慎计入合计 | currency | 否 | 系统计算 | 资金录入 | 否 | 谨慎计入字段合计 |
| `retirement_target_amount` | 目标退休资金 | currency | 否 | 系统计算 | 首页、结果页、模拟 | 是 | 年退休支出除以退休年支取比例后的金额 |
| `retirement_progress_ratio` | 退休进度 | percentage | 否 | 系统计算 | 首页、结果页 | 是 | 可退休资金除以目标退休资金 |
| `financial_retirement_year` | 财务退休年份 | integer | 否 | 系统计算 | 首页、结果页、模拟 | 是 | 预测首次达到目标退休资金的年份 |
| `financial_retirement_age` | 财务退休年龄 | number | 否 | 系统计算 | 首页、结果页 | 是 | 预测首次达到目标时用户年龄 |
| `years_to_financial_retirement` | 距离财务退休年数 | number | 否 | 系统计算 | 首页、结果页 | 否 | 当前到财务退休之间的时间差 |
| `months_to_financial_retirement` | 距离财务退休月数 | number | 否 | 系统计算 | 首页、结果页、模拟 | 否 | 当前到财务退休之间的月数 |
| `retirement_gap_amount` | 距离目标还差金额 | currency | 否 | 系统计算 | 首页 | 否 | 目标退休资金减去当前可退休资金 |
| `retire_before_statutory` | 是否早于法定退休 | boolean | 否 | 系统计算 | 首页、结果页 | 是 | 财务退休时间是否早于法定退休时间 |

## 7. 变化追踪字段

这组字段用于首页“最近变化”卡片。

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `progress_change_monthly` | 月度进度变化 | percentage | 否 | 系统计算 | 首页 | 否 | 最近一个月退休进度变化 |
| `contribution_gain_monthly` | 月度新增投入贡献 | currency | 否 | 系统计算 | 首页 | 否 | 最近一个月由新增投入带来的增长 |
| `financial_retirement_timeline_delta` | 财务退休时间变化 | duration | 否 | 系统计算 | 首页、模拟 | 否 | 较上次计算提前或推迟了多久 |

## 8. 系统字段

这组字段用于数据管理和同步展示。

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `assets_last_updated_at` | 资产最近更新时间 | datetime | 否 | 系统写入 | 首页、资金录入 | 否 | 用户最后一次更新资产金额的时间 |
| `params_last_updated_at` | 参数最近更新时间 | datetime | 否 | 系统写入 | 设置 | 否 | 用户最后一次更新参数的时间 |
| `calculation_updated_at` | 结果最近计算时间 | datetime | 否 | 系统写入 | 首页、结果页 | 否 | 系统最后一次完成计算的时间 |

## 8.1 计入控制字段

| 字段 ID | 字段名称 | 类型 | 必填 | 默认值 | 页面 | 参与计算 | 说明 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `asset_include_override` | 资产计入开关 | boolean/nullable | 否 | `null` | 资金录入 | 是 | `null` 表示按系统默认；`true/false` 表示用户手动指定计入或不计入 |

## 9. MVP 必备字段

如果只从 MVP 能跑通的角度看，至少需要这些字段：

- `current_age`
- `gender`
- `quick_cash_savings`
- `quick_investments`
- `quick_other_liquid_assets`
- `monthly_retirement_spending`
- `monthly_new_contribution`
- `retirement_withdrawal_rate`
- `retirement_available_assets`
- `retirement_target_amount`
- `retirement_progress_ratio`
- `financial_retirement_year`
- `statutory_retirement_age`
- `statutory_retirement_year`
- `retire_before_statutory`

## 10. 一句话结论

这份字段字典的核心原则是：

**用户只录入自己看得懂的账户金额和少量关键参数，系统负责生成可退休资金、目标退休资金、退休进度和财务退休时间。**
