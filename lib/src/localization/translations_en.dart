import 'translations_en_generated.dart';

final Map<String, String> _englishTranslations = {
  ...generatedEnglishTranslations,
  '世界织机': 'World-Weaver',
  '设置': 'Settings',
  '全局设置': 'Global settings',
  '简体中文': 'Simplified Chinese',
  '语言': 'Language',
  '界面语言': 'Interface language',
  '取消': 'Cancel',
  '关闭': 'Close',
  '保存': 'Save',
  '返回': 'Back',
  '创建': 'Create',
  '删除': 'Delete',
  '编辑': 'Edit',
  '确认': 'Confirm',
  '下一步': 'Next',
  '上一步': 'Previous',
  '完成': 'Finish',
  '开始': 'Start',
  '设定': 'Lore',
  '角色': 'Cast',
  '文游': 'Play',
  '世界': 'World',
  '世界志': 'World Bible',
  '实体': 'Entities',
  '人物与政权': 'Characters & Governments',
  '阵营': 'Factions',
  '阵营与派系': 'Factions & Groups',
  '推演': 'Simulation',
  '时间线': 'Timeline',
  '控制': 'Control',
  '控制台': 'Control',
  '新手教程': 'Beginner tour',
  '重新开始教程': 'Restart tutorial',
  '创建空白世界': 'Create a blank world',
  '创建世界': 'Create world',
  '新建空白世界': 'New blank world',
  '导入 .worldsim': 'Import .worldsim',
  '世界名称': 'World name',
  '例如：群星坠落之后': 'For example: After the Stars Fell',
  '请输入世界名称': 'Enter a world name',
  '一句话构想（可留空）': 'One-line premise (optional)',
  '先写最重要的一点，细节可以以后再补。':
      'Start with the most important idea. You can add details later.',
  '帮助与学习': 'Help & learning',
  '完整模式': 'Advanced mode',
  '简化模式': 'Simple mode',
  '简化': 'Simple',
  '完整': 'Advanced',
  '综合规划': 'Plan everything',
  '世界背景': 'World background',
  '政权与势力': 'Governments & powers',
  '角色与人物': 'Characters',
  '政权': 'Government',
  '生成策略': 'Generation strategy',
  '结构化生成策略': 'Structured generation strategy',
  '自动（推荐）': 'Automatic (recommended)',
  '深度规划': 'Deep planning',
  '快速直出': 'Direct generation',
  '按厂商能力自动选择；DeepSeek 会先规划再整理，其他模型保留原生思考。':
      'Choose by provider capability. DeepSeek plans before formatting; '
      'other models keep their native reasoning.',
  '先生成简洁规划摘要，再单独输出结构化结果。质量更稳，但会增加一次调用。':
      'Create a concise plan first, then produce the structured result '
      'separately. More reliable, but adds one model call.',
  '直接生成结构化结果。速度和费用更低，复杂设定可能不够充分。':
      'Generate the structured result directly. Faster and cheaper, but '
      'complex settings may be less developed.',
  '人物、组织和国家可以由不同模型扮演。你负责确认设定，需要时也能亲自接管。':
      'Characters, organizations, and nations can be played by different models. '
      'You approve the canon and can take control whenever needed.',
  '密钥不会进入世界数据库、日志、Git 或 .worldsim 存档。连接测试可能产生服务商请求和少量费用。':
      'Keys never enter the world database, logs, Git, or .worldsim archives. '
      'Connection tests may send a provider request and incur a small charge.',
  '下一步：建立第一个行动者。先完成世界概览，再到“人物与政权”中建立角色或组织。':
      'Next: create your first actor. Finish the world overview, then add a '
      'character or organization under Characters & Governments.',
  r'${documents.length} 份设定文档': r'Lore documents: ${documents.length}',
  r'${entities.length} 个角色或政权 · ${relations.length} 条关系':
      r'Actors: ${entities.length} · Relations: ${relations.length}',
  r'还差 ${2 - entities.length} 名行动者':
      r'Actors still needed: ${2 - entities.length}',
  '① 开始新回合': '① Start a new turn',
  '① 创建人物场景': '① Create a character scene',
  r'② 让 AI 提案（$eligibleAgents 席）':
      r'② Ask AI for proposals ($eligibleAgents seats)',
  r'③ 审阅并裁定（${pendingItems.length}）':
      r'③ Review and adjudicate (${pendingItems.length})',
  '自己补充行动': 'Add an action yourself',
  '裁定并提交场景事件': 'Adjudicate and submit the scene event',
  '判词模型': 'Adjudication model',
  'AI 起草判词': 'Draft verdict with AI',
  '尚未配置模型；你仍可手动填写判词。':
      'No model is configured. You can still write the verdict yourself.',
  '主持判词': 'Host verdict',
  '说明行动结果、原因、代价与后续影响；AI 只起草，最终由你确认。':
      'Explain the result, reason, cost, and follow-up effects. AI only '
      'drafts; you make the final decision.',
  '公开叙事': 'Public narrative',
  '私密行动不会向其他席位公开这段文字。':
      'This text will not be revealed to other seats for a private action.',
  '确认裁定并发生': 'Confirm adjudication and apply',
  '让 AI 提交本轮行动': 'Ask AI to submit actions for this turn',
  '每个 AI 席位可以同时提出主行动和配套行动，随后全部进入主持裁定，不会直接成为事实。':
      'Each AI seat can propose a main action and supporting actions. All '
      'proposals go to host adjudication and do not become facts immediately.',
  '快速 · 1 项': 'Quick · 1 action',
  '标准 · 2 项': 'Standard · 2 actions',
  '丰富 · 3 项': 'Rich · 3 actions',
  r'预计生成 ${eligibleAgents * actionsPerSeat} 项提案。数量越多，模型输出 Token 和费用通常越高。':
      r'About ${eligibleAgents * actionsPerSeat} proposals will be generated. '
      'More proposals usually use more output tokens and cost more.',
  '模型会把行动分成主行动、外交/情报/资源/支援等不同方向，避免重复同一件事。':
      'The model will separate the main action from diplomacy, intelligence, '
      'resources, support, and other directions instead of repeating one idea.',
  r'生成 ${eligibleAgents * actionsPerSeat} 项提案':
      r'Generate ${eligibleAgents * actionsPerSeat} proposals',
  r'正在让 $eligibleAgents 个 AI 席位分别准备 $acceptedCount 项行动…':
      r'Asking $eligibleAgents AI seats to prepare $acceptedCount actions each…',
  r'AI 提案完成 · 共 $proposalCount 项': r'AI proposals ready · $proposalCount total',
  r'$succeeded 个 AI 席位成功提交。所有行动仍需你确认后才会结算。':
      r'$succeeded AI seats submitted successfully. All actions still require '
      'your confirmation before resolution.',
  '进入主持裁定': 'Open host adjudication',
  '建立场景并选择参与者': 'Create a scene and choose its participants',
  '建立一个新的宏观回合': 'Create a new strategic turn',
  '请先配置 AI 席位，或自己补充行动': 'Configure AI seats first, or add actions yourself',
  '让角色依次提出行动': 'Let each character propose actions',
  '每个 AI 席位默认可提出 2 项行动': 'Each AI seat proposes 2 actions by default',
  '逐项通过、驳回并填写判词': 'Approve or reject each action and write a verdict',
  '审阅全部命令，让 AI 起草判词后统一结算':
      'Review every order, optionally draft verdicts with AI, then resolve',
  '创建场景': 'Create scene',
  '开始回合': 'Start turn',
  '收集行动': 'Collect actions',
  '主持裁定': 'Host adjudication',
  r'$pendingCount 项待裁定': r'$pendingCount awaiting adjudication',
  r'主持裁定 · ${widget.run.title}': r'Host adjudication · ${widget.run.title}',
  r'本轮共 ${widget.preview.actions.length} 项行动。你可以自己判，也可以先让 AI 起草；任何 AI 建议都要经你确认后才会结算。':
      r'This turn contains ${widget.preview.actions.length} actions. Decide '
      'them yourself or ask AI for a draft; no AI suggestion is resolved '
      'until you confirm it.',
  'AI 主持草案': 'AI host draft',
  '给主持人的补充要求（可留空）': 'Extra guidance for the host (optional)',
  '例如：本轮更重视经济约束，避免直接爆发全面战争。':
      'For example: emphasize economic constraints and avoid an immediate '
      'total war this turn.',
  'AI 起草全部判词': 'Draft all verdicts with AI',
  '尚未配置模型；你仍可手动完成全部裁定。':
      'No model is configured. You can still adjudicate everything manually.',
  '本轮主持总结（创作者可见）': 'Turn summary (creator only)',
  '逐项判定': 'Decide each action',
  '冲突与反制': 'Conflicts and counters',
  '双方互相反制': 'Both sides counter each other',
  '争夺同一目标': 'Competing for the same target',
  '规则裁定': 'Rule adjudication',
  '应用规则': 'Apply rule',
  '跳过规则': 'Skip rule',
  '返回收集行动': 'Return to action collection',
  '确认裁定并结算': 'Confirm adjudication and resolve',
  '涉及冲突或反制': 'Involves a conflict or counter',
  '通过': 'Approve',
  '驳回': 'Reject',
  '说明结果、原因、代价和后续影响。':
      'Explain the result, reason, cost, and follow-up effects.',
  '会进入其他角色可见的世界记录。':
      'This will enter the world record visible to other characters.',
  '这是私密行动：判词只供创作者与相关席位查看，不进入公开叙事。':
      'This is a private action. Its verdict is visible only to the creator '
      'and relevant seats and will not enter the public narrative.',
  '推演记录': 'Simulation record',
  '全部审计记录': 'All audit records',
  '只看推演': 'Simulation only',
  '全部审计': 'All audit logs',
  '还没有推演结果': 'No simulation results yet',
  '历史尚未开始': 'History has not started',
  '先开始回合、收集行动并完成主持裁定，结果会出现在这里。':
      'Start a turn, collect actions, and finish host adjudication. The '
      'results will appear here.',
  '创建一次推演并提交结果，第一条世界事件会出现在这里。':
      'Create a simulation and submit its result. The first world event will '
      'appear here.',
  '创作者可见': 'Creator only',
  '放大到人物场景': 'Zoom into a character scene',
  '本轮行动提案': 'Turn proposals',
  '逐项裁定队列': 'Adjudication queue',
  '等待 AI 或玩家提交本轮行动': 'Waiting for AI or player actions this turn',
  '没有待处理行动': 'No pending actions',
  r'待统一裁定 · ${_visibilityLabel(action.visibility)}':
      r'Awaiting batch adjudication · ${_visibilityLabel(action.visibility)}',
  '请点击上方“③ 审阅并裁定”统一处理':
      'Use “③ Review and adjudicate” above to process them together',
  '裁定队首': 'Adjudicate next',
  '等待前序行动': 'Waiting for the previous action',
  '宏观回合结算': 'Strategic turn resolved',
  '人物场景结束': 'Character scene ended',
  '长期记忆已整理': 'Long-term memory organized',
  '角色控制配置已更新': 'Seat control updated',
  '主持权配置已更新': 'Host control updated',
  '推演已开始': 'Simulation started',
  '推演已暂停': 'Simulation paused',
  '推演已恢复': 'Simulation resumed',
  '规则效果': 'Rule effect',
  '未知行动者': 'Unknown actor',
  r'公开结果：\n$publicNarrative': r'Public result:\n$publicNarrative',
  r'本轮已经结算 $rawActionsCount 项行动；详细结果保存在创作者记录中。':
      r'$rawActionsCount actions were resolved this turn. Detailed results '
      'are stored in the creator record.',
  r'私密行动：${intent!.trim()}': r'Private action: ${intent!.trim()}',
  '这是一条角色控制配置记录，不属于推演剧情。':
      'This is a seat-control audit record, not a simulation event.',
  '这是一条主持权配置记录，不属于推演剧情。':
      'This is a host-control audit record, not a simulation event.',
  '系统整理了一份长期记忆，不会直接改变世界状态。':
      'The system organized a long-term memory. It does not directly change '
      'the world state.',
  '这是一条仅供创作者查阅的内部审计记录。':
      'This is an internal audit record visible only to the creator.',
  '私密': 'Private',
  '部分相关方可知': 'Relevant parties only',
  '公开': 'Public',
  '仅创作者': 'Creator only',
  '请补充这份世界背景，列出主要冲突、社会秩序和需要我决定的问题。':
      'Please expand this world background, list its main conflicts, social '
      'order, and the questions I need to decide.',
  '国策本': 'Strategy game',
  '个人本': 'Character game',
  '选择文游类型': 'Choose game type',
  '精简': 'Concise',
  '沉浸': 'Immersive',
  '精简文本': 'Concise text',
  '沉浸文本': 'Immersive text',
  'AI 文本长度': 'AI text length',
  '参演与控制': 'Participation & control',
  '参演者会独立提交行动；NPC 由主持控制；从属角色跟随其主体。':
      'Participants submit actions independently; NPCs are controlled by the '
      'host; attached actors follow their principal.',
  '从属或共享控制主体': 'Principal or shared-control actor',
  '没有主体时保持独立。': 'Leave empty to keep this actor independent.',
  '普通忠诚': 'Normal loyalty',
  '绝对忠诚': 'Absolute loyalty',
  '信息可见性': 'Information visibility',
  '简介可见性': 'Summary visibility',
  '仅创作者可见': 'Creator only',
  '每个回合依次收集行动、主持裁定，再把结果写入世界。':
      'Each turn collects actions, lets the host adjudicate them, and then '
      'commits the outcome to the world.',
  '打开事件聚焦场景': 'Open focused event scene',
  '全部': 'All',
  '深入 · 4 项': 'Deep · 4 actions',
  '完整 · 5 项': 'Full · 5 actions',
  '场外通讯': 'Communications',
  '通讯': 'Communications',
  '聊天': 'Chat',
  '正式协商': 'Formal negotiations',
  '闲聊负责氛围；交易、结盟与谈判必须走正式协商，另一方明确回复后才成立。':
      'Chat builds atmosphere. Trades, alliances, and negotiations must use a '
      'formal proposal and only take effect after the other side responds.',
  '新建群聊': 'New group chat',
  '让 AI 闲聊': 'Let AI chat',
  '发起正式协商': 'Start formal negotiation',
  '群聊名称': 'Group name',
  '公开频道': 'Public channel',
  '说点什么……': 'Write a message…',
  '这里还没人说话。': 'No messages yet.',
  '还没有可见聊天。可以先创建一个群聊。': 'No visible chats yet. Create a group to get started.',
  '尚无正式协商。交易和谈判不会被默认判定成功。':
      'No formal negotiations yet. Trades and negotiations are never assumed '
      'to succeed.',
  '交易': 'Trade',
  '结盟': 'Alliance',
  '谈判': 'Negotiation',
  '支援': 'Support',
  '邀请': 'Invitation',
  '等待对方回复': 'Awaiting response',
  '已接受': 'Accepted',
  '已拒绝': 'Rejected',
  '对方提出还价': 'Counteroffer received',
  '已过期': 'Expired',
  '接受': 'Accept',
  '拒绝': 'Reject',
  '拒绝该提案': 'Reject proposal',
  '提出还价': 'Make counteroffer',
  '新的条件': 'New terms',
  '送出还价': 'Send counteroffer',
  '送达对方': 'Deliver to other side',
  '发起方': 'Initiator',
  '协商类型': 'Negotiation type',
  '提案内容与条件': 'Proposal and terms',
  '写明交换条件、期限和希望对方作出的承诺。':
      'State the exchange terms, deadline, and commitments you expect.',
  '未填写内容': 'No details provided',
  '未知成员': 'Unknown member',
  '未知对象': 'Unknown actor',
  '未知发起者': 'Unknown initiator',
  '未知回复方': 'Unknown respondent',
  '系统': 'System',
  'AI 社交模拟': 'AI social simulation',
  '关闭后不会自动生成群聊和回合间闲聊，也不会产生相关 Token 消耗。':
      'When disabled, the app will not generate ambient chats between turns or '
      'spend tokens on them.',
  'AI 规划阵营树': 'Plan faction tree with AI',
  'AI 阵营规划': 'AI faction planning',
  'AI 会依据现有世界设定规划大阵营、下级派系，并建议已有政权或角色的归属。结果仍需你确认。':
      'AI will plan major factions and subfactions from the current lore and '
      'suggest memberships for existing actors. You review everything first.',
  '审核阵营与下级派系': 'Review factions and subfactions',
  '生成阵营草案': 'Generate faction draft',
  '阵营与下级派系草案': 'Faction and subfaction draft',
  '大阵营': 'Major faction',
  '下级派系': 'Subfaction',
  '建议成员': 'Suggested members',
  'AI 一键完善资料': 'Build world with AI',
  '分四阶段生成完整资料': 'Build complete material in four stages',
  '依次生成世界背景、政权、角色、关系与阵营；每一部分完成后都会保存在本次草稿中。':
      'Generate the background, governments, characters, relationships, and '
      'factions in stages. Each completed stage is saved in this draft.',
  '使用模型': 'Model',
  '补充要求（可留空）': 'Additional requirements (optional)',
  '例如：至少有三个跨国大阵营，每个阵营包含两到三个内部派系。':
      'For example: at least three international blocs, each with two or three '
      'internal factions.',
  '保存并关闭': 'Save and close',
  '放弃草稿': 'Discard draft',
  '已恢复上次未送出的行动': 'Restored your unsent action.',
  '已恢复上次未完成的草稿。关闭窗口也会继续保留。':
      'Restored your unfinished draft. Closing this window will keep it.',
  '已恢复上次未完成的判词草稿。': 'Restored your unfinished verdict draft.',
  '已恢复上次未完成的主持裁定': 'Restored your unfinished host adjudication.',
  '返回行动列表不会丢失；确认结算后草稿会自动清除。':
      'Returning to the action list keeps this draft. It is cleared after you '
      'confirm the resolution.',
  '拖动节点排版 · 拖动画布 · 滚轮缩放':
      'Drag nodes to arrange · drag canvas to pan · wheel to zoom',
  '推演身份': 'Simulation identity',
  '当前身份已不存在。': 'This identity no longer exists.',
  '已经开始过正式推演；如需切换国策本/个人本，请复制为新世界。':
      'This world already has committed simulation history. Duplicate it into '
      'a new world to switch between strategy and character play.',
  '无': 'None',
  r'${field.label} · 谁能看到': r'${field.label} · Visibility',
  r'配置席位 · ${entity.name}': r'Configure seat · ${entity.name}',
  r'由谁扮演 · ${entity.name}': r'Who plays · ${entity.name}',
  r'编辑实体 · ${entity.name}': r'Edit entity · ${entity.name}',
  r'关闭场景 · ${run.title}': r'Close scene · ${run.title}',
  r'提交到「${run.title}」': r'Submit to “${run.title}”',
  r'世界时间：${worldClock.label}': r'World time: ${worldClock.label}',
  r'你的待裁定行动：${ownPending.length}':
      r'Your pending actions: ${ownPending.length}',
  r'预计生成 ${eligibleAgents * actionsPerSeat} 项提案。':
      r'Expected proposals: ${eligibleAgents * actionsPerSeat}.',
  r'正在让 $eligibleAgents 个 AI 席位分别准备 ':
      r'Asking $eligibleAgents AI seats to prepare ',
  r'${comparison.leftBranch.name} 独有 ':
      r'Unique to ${comparison.leftBranch.name} ',
  r'${comparison.rightBranch.name} 独有 ':
      r'Unique to ${comparison.rightBranch.name} ',
  r'${field.label} 必须是数字': r'${field.label} must be a number',
  r'${profile.name} 的生成策略': r'Generation strategy for ${profile.name}',
  r'“${widget.initialRelation!.type}”将从当前分支删除，并留下可回放事件。':
      r'“${widget.initialRelation!.type}” will be removed from this branch and recorded as a replayable event.',
  r'“${widget.initialRule!.name}”将从当前分支删除，并留下可回放事件。':
      r'“${widget.initialRule!.name}” will be removed from this branch and recorded as a replayable event.',
  r'本轮共 ${widget.preview.actions.length} 项行动。':
      r'Actions this turn: ${widget.preview.actions.length}.',
  r'成功概率 ${(_successWeight * 100).toStringAsFixed(0)}%':
      r'Success chance ${(_successWeight * 100).toStringAsFixed(0)}%',
  r'创造度 ${temperature.toStringAsFixed(1)}':
      r'Creativity ${temperature.toStringAsFixed(1)}',
  r'导出失败：$error': r'Export failed: $error',
  r'导入失败：$error': r'Import failed: $error',
  r'第 $number 步': r'Step $number',
  r'读取模型服务失败：$error': r'Failed to load model provider: $error',
  r'读取模型失败：$error': r'Failed to load models: $error',
  r'读取阵营失败：$error': r'Failed to load factions: $error',
  r'概率 ${(_resolution!.probability! * 100).toStringAsFixed(1)}%':
      r'Probability ${(_resolution!.probability! * 100).toStringAsFixed(1)}%',
  r'公式结果 ${_resolution!.formulaResult}':
      r'Formula result ${_resolution!.formulaResult}',
  r'共 ${items.length} 个文件 · ${_formatBytes(total)}':
      r'${items.length} files · ${_formatBytes(total)}',
  r'共同事件 ${comparison.commonEventCount}':
      r'Common events ${comparison.commonEventCount}',
  r'将从当前世界删除“${attachment.fileName}”。历史事件仅保留名称、大小和哈希审计。':
      r'“${attachment.fileName}” will be removed from this world. Historical events retain only its name, size, and hash audit.',
  r'可信度 ${(fact.confidence * 100).round()}%':
      r'Confidence ${(fact.confidence * 100).round()}%',
  r'另有 ${events.length - 20} 个事件未展开':
      r'${events.length - 20} more events are collapsed',
  r'模拟 · ${widget.rule.name}': r'Simulate · ${widget.rule.name}',
  r'默认模型已改为 $selected': r'Default model changed to $selected',
  r'请输入世界名称“$projectName”以确认删除。':
      r'Enter the world name “$projectName” to confirm deletion.',
  r'请输入完整名称“${entity.name}”以确认删除。':
      r'Enter the full name “${entity.name}” to confirm deletion.',
  r'入门进度：已完成 $completed / 3 步':
      r'Getting started: $completed / 3 steps complete',
  r'删除“${entity.name}”？': r'Delete “${entity.name}”?',
  r'删除“${profile.name}”？': r'Delete “${profile.name}”?',
  r'删除“$projectName”？': r'Delete “$projectName”?',
  r'删除失败：$error': r'Deletion failed: $error',
  r'生成策略已改为 ${selected.label}':
      r'Generation strategy changed to ${selected.label}',
  r'事件 ${summary.startSequence}–${summary.endSequence}':
      r'Events ${summary.startSequence}–${summary.endSequence}',
  r'输入 $${price.inputUsdPerMillion.toStringAsFixed(4)} / 100万':
      r'Input $${price.inputUsdPerMillion.toStringAsFixed(4)} / 1M',
  r'输出 $${price.outputUsdPerMillion.toStringAsFixed(4)} / 100万':
      r'Output $${price.outputUsdPerMillion.toStringAsFixed(4)} / 1M',
  r'无法读取模型服务引用：$error': r'Unable to inspect model-provider references: $error',
  r'无法读取删除范围：$error': r'Unable to inspect deletion scope: $error',
  r'选择 ${profile.name} 的默认模型': r'Choose the default model for ${profile.name}',
  r'已加入 ${result.factionCount} 个阵营 / 派系，':
      r'Added ${result.factionCount} factions or subfactions, ',
  r'已加入 ${summary.documentCount} 篇背景草稿、':
      r'Added ${summary.documentCount} background drafts, ',
  r'已请求取消 $count 个模型操作。': r'Requested cancellation of $count model operations.',
  r'已删除 ${entity.name}': r'Deleted ${entity.name}',
  r'已提交 ${result.committedActionCount} 项、':
      r'Committed ${result.committedActionCount} actions, ',
  r'以 ${actor.name} 的身份行动': r'Act as ${actor.name}',
  r'有限自动运行 · ${_autoRunStatusLabel(status)} · ':
      r'Bounded auto-run · ${_autoRunStatusLabel(status)} · ',
  r'正在测试 ${profile.name}…': r'Testing ${profile.name}…',
  r'正在读取 ${profile.name} 的模型…': r'Loading models for ${profile.name}…',
  r'掷值 ${(_resolution!.roll! * 100).toStringAsFixed(1)}%':
      r'Roll ${(_resolution!.roll! * 100).toStringAsFixed(1)}%',
  r'重要关系 ${widget.relations.length}':
      r'Key relationships ${widget.relations.length}',
  r'状态差异 ${comparison.stateChanges.length}':
      r'State differences ${comparison.stateChanges.length}',
  r'状态对比 · ${entity.name}': r'State comparison · ${entity.name}',
  r'自动 ${currentAutoRun.completedSteps}/${currentAutoRun.maxSteps}':
      r'Auto ${currentAutoRun.completedSteps}/${currentAutoRun.maxSteps}',
};

final List<_TranslationPattern> _translationPatterns = _englishTranslations
    .entries
    .where((entry) => entry.key.contains(r'$'))
    .map(_TranslationPattern.fromEntry)
    .toList(growable: false);

String translateEnglish(String source) {
  final exact = _englishTranslations[source];
  if (exact != null) return exact;
  final worldTime = RegExp(r'^世界时间：第 (\d+) (.+)$').firstMatch(source);
  if (worldTime != null) {
    final unit = translateEnglish(worldTime.group(2)!);
    return 'World time: $unit ${worldTime.group(1)}';
  }
  final sceneAnchor = RegExp(r'^场景锚点：第 (\d+) (.+)$').firstMatch(source);
  if (sceneAnchor != null) {
    final unit = translateEnglish(sceneAnchor.group(2)!);
    return 'Scene anchor: $unit ${sceneAnchor.group(1)}';
  }
  for (final pattern in _translationPatterns) {
    final translated = pattern.apply(source);
    if (translated != null) return translated;
  }
  if (source.startsWith('更新于 ')) {
    return 'Updated ${source.substring('更新于 '.length)}';
  }
  if (source.endsWith('\n已启用')) {
    return '${source.substring(0, source.length - '\n已启用'.length)}\nEnabled';
  }
  if (source.endsWith('\n已停用')) {
    return '${source.substring(0, source.length - '\n已停用'.length)}\nDisabled';
  }
  return source;
}

class _TranslationPattern {
  _TranslationPattern(this.pattern, this.translation);

  factory _TranslationPattern.fromEntry(MapEntry<String, String> entry) {
    final placeholders = RegExp(r'\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_.]*');
    final sourceParts = <String>[];
    var offset = 0;
    for (final match in placeholders.allMatches(entry.key)) {
      sourceParts.add(RegExp.escape(entry.key.substring(offset, match.start)));
      sourceParts.add('(.*?)');
      offset = match.end;
    }
    sourceParts.add(RegExp.escape(entry.key.substring(offset)));
    return _TranslationPattern(
      RegExp('^${sourceParts.join()}\$', dotAll: true),
      entry.value,
    );
  }

  final RegExp pattern;
  final String translation;

  String? apply(String source) {
    final match = pattern.firstMatch(source);
    if (match == null) return null;
    var capture = 1;
    return translation.replaceAllMapped(
      RegExp(r'\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_.]*'),
      (_) => match.group(capture++) ?? '',
    );
  }
}
