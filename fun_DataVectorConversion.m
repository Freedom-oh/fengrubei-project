function assemParaVectorStruct = fun_DataVectorConversion(assemParaStruct)
% fun_DataVectorConversion - 将 assemParaStruct 转换为 assemParaVectorStruct
%
% 输入参数:
%   assemParaStruct - 结构体，包含构件和组件的原始参数
%
% 输出参数:
%   assemParaVectorStruct - 结构体，存储转换后的构件和组件的不平衡/跳动等参数
%
% 说明:
%   该函数的相位系统与 assemParaStruct 结构体中的相位系统一致。
%   相位单位假设为度（degrees），使用 cosd 和 sind 进行转换。
%
%   字段说明:
%   - 与 assemParaStruct 一致的字段直接引用。
%   - engineID: 发动机ID，字符串类型。
%   - isVibration: 是否振动，数值类型（2-未测量；1-振动超标；0-振动合格）。
%   - CMO: 质心偏移，三维向量 [x,y,z]，基于 CMA 和 CMP。
%   - PAII: 惯性主轴倾斜，三维向量 [x,y,z]，基于 PAIA 和 PAIP。
%   - EI: 端面倾斜，三维向量 [x,y,z]，基于 TRA 和 TRP。
%   - CO: 柱面不同轴，三维向量 [x,y,z]，基于 DRA 和 DRP。
%   - TR-EIR: 涡轮转子端面倾斜真实测量值，三维向量 [x,y,z]，基于 TR-TRAR 和 TR-TRPR。
%   - TR-COR: 涡轮转子柱面不同轴真实测量值，三维向量 [x,y,z]，基于 TR-DRAR 和 TR-DRPR。
%   - CR-EIR: 压气机转子端面倾斜真实测量值，三维向量 [x,y,z]，基于 CR-TRAR 和 CR-TRPR。
%   - CR-COR: 压气机转子柱面不同轴真实测量值，三维向量 [x,y,z]，基于 CR-DRAR 和 CR-DRPR。
%   - CRCMOR: 压气机转子质心偏移真实测量值，三维向量 [x,y,z]，基于 CRCMA 和 CRCMP。
%   - TRCMOR: 涡轮转子质心偏移真实测量值，三维向量 [x,y,z]，基于 TRCMA 和 TRCMP。
%   - CRPAIIR: 压气机转子惯性主轴倾斜真实测量值，三维向量 [x,y,z]，基于 CRPAIA 和 CRPAIP。
%   - TRPAIIR: 涡轮转子惯性主轴倾斜真实测量值，三维向量 [x,y,z]，基于 TRPAIA 和 TRPAIP。
%
%   编号规则:
%   - 构件编号后缀，如 CMO1, CMO2 等；一二级盘为 _1。
%   - 三级盘轴 EI 和 CO 有 1F, 1R。
%   - TR 和 CR 有测量位置 T/A 或 N/L。

% 初始化输出结构体
assemParaVectorStruct = struct();

% 直接引用的字段（假设 assemParaStruct 有这些字段）
% 这里列出所有一致的字段，但由于未指定，假设复制所有非转换字段
% 用户说“与assemParaStruct结构体中的字段名称一致的 可以直接引用”，但未列出具体哪些。
% 为了完整性，假设复制整个结构体，然后覆盖转换字段。
assemParaVectorStruct = assemParaStruct;

% 添加或覆盖特定字段
% engineID 和 isVibration 需要从输入或默认？查询中未指定来源，假设输入中有或添加默认。
% 假设 assemParaStruct 有 engineID 和 isVibration，如果没有，需要添加。
if isfield(assemParaStruct, 'engineID')
    assemParaVectorStruct.engineID = assemParaStruct.engineID;
else
    assemParaVectorStruct.engineID = 'XXXXXX'; % 默认
end
if isfield(assemParaStruct, 'isVibration')
    assemParaVectorStruct.isVibration = assemParaStruct.isVibration;
else
    assemParaVectorStruct.isVibration = 2; % 默认未测量
end

% 转换函数：二维 [amp, phase] 到三维 [x, y, z]，z=0
convert2Dto3D = @(amp, phase) [amp * cosd(phase), amp * sind(phase), 0];

% 假设构件数量，基于描述，假设有 1,2,3 等
% 对于一二级盘，编号 _1
% 三级盘轴 1F,1R
% 这里简化，假设有 fields 如 CMA1, CMP1 等

% CMO: 质心偏移
for i = 1:3 % 假设 1,2,3
    if isfield(assemParaStruct, ['CMA', num2str(i)]) && isfield(assemParaStruct, ['CMP', num2str(i)])
        amp = assemParaStruct.(['CMA', num2str(i)]);
        phase = assemParaStruct.(['CMP', num2str(i)]);
        assemParaVectorStruct.(['CMO', num2str(i)]) = convert2Dto3D(amp, phase);
    end
end
% 一二级盘 _1
if isfield(assemParaStruct, 'CMA_1') && isfield(assemParaStruct, 'CMP_1')
    amp = assemParaStruct.CMA_1;
    phase = assemParaStruct.CMP_1;
    assemParaVectorStruct.CMO_1 = convert2Dto3D(amp, phase);
end

% PAII: 惯性主轴倾斜
for i = 1:3
    if isfield(assemParaStruct, ['PAIA', num2str(i)]) && isfield(assemParaStruct, ['PAIP', num2str(i)])
        amp = assemParaStruct.(['PAIA', num2str(i)]);
        phase = assemParaStruct.(['PAIP', num2str(i)]);
        assemParaVectorStruct.(['PAII', num2str(i)]) = convert2Dto3D(amp, phase);
    end
end
if isfield(assemParaStruct, 'PAIA_1') && isfield(assemParaStruct, 'PAIP_1')
    amp = assemParaStruct.PAIA_1;
    phase = assemParaStruct.PAIP_1;
    assemParaVectorStruct.PAII_1 = convert2Dto3D(amp, phase);
end

% EI: 端面倾斜
for i = 1:3
    if isfield(assemParaStruct, ['TRA', num2str(i)]) && isfield(assemParaStruct, ['TRP', num2str(i)])
        amp = assemParaStruct.(['TRA', num2str(i)]);
        phase = assemParaStruct.(['TRP', num2str(i)]);
        assemParaVectorStruct.(['EI', num2str(i)]) = convert2Dto3D(amp, phase);
    end
end
% 三级盘轴 1F,1R
if isfield(assemParaStruct, 'TRA1F') && isfield(assemParaStruct, 'TRP1F')
    amp = assemParaStruct.TRA1F;
    phase = assemParaStruct.TRP1F;
    assemParaVectorStruct.EI1F = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'TRA1R') && isfield(assemParaStruct, 'TRP1R')
    amp = assemParaStruct.TRA1R;
    phase = assemParaStruct.TRP1R;
    assemParaVectorStruct.EI1R = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'TRA_1') && isfield(assemParaStruct, 'TRP_1')
    amp = assemParaStruct.TRA_1;
    phase = assemParaStruct.TRP_1;
    assemParaVectorStruct.EI_1 = convert2Dto3D(amp, phase);
end

% CO: 柱面不同轴
for i = 1:3
    if isfield(assemParaStruct, ['DRA', num2str(i)]) && isfield(assemParaStruct, ['DRP', num2str(i)])
        amp = assemParaStruct.(['DRA', num2str(i)]);
        phase = assemParaStruct.(['DRP', num2str(i)]);
        assemParaVectorStruct.(['CO', num2str(i)]) = convert2Dto3D(amp, phase);
    end
end
if isfield(assemParaStruct, 'DRA1F') && isfield(assemParaStruct, 'DRP1F')
    amp = assemParaStruct.DRA1F;
    phase = assemParaStruct.DRP1F;
    assemParaVectorStruct.CO1F = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'DRA1R') && isfield(assemParaStruct, 'DRP1R')
    amp = assemParaStruct.DRA1R;
    phase = assemParaStruct.DRP1R;
    assemParaVectorStruct.CO1R = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'DRA_1') && isfield(assemParaStruct, 'DRP_1')
    amp = assemParaStruct.DRA_1;
    phase = assemParaStruct.DRP_1;
    assemParaVectorStruct.CO_1 = convert2Dto3D(amp, phase);
end

% TR-EIR: T 和 A
if isfield(assemParaStruct, 'TR-TRAR_T') && isfield(assemParaStruct, 'TR-TRPR_T')
    amp = assemParaStruct.('TR-TRAR_T');
    phase = assemParaStruct.('TR-TRPR_T');
    assemParaVectorStruct.('TR-EIR_T') = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'TR-TRAR_A') && isfield(assemParaStruct, 'TR-TRPR_A')
    amp = assemParaStruct.('TR-TRAR_A');
    phase = assemParaStruct.('TR-TRPR_A');
    assemParaVectorStruct.('TR-EIR_A') = convert2Dto3D(amp, phase);
end

% TR-COR: T 和 A
if isfield(assemParaStruct, 'TR-DRAR_T') && isfield(assemParaStruct, 'TR-DRPR_T')
    amp = assemParaStruct.('TR-DRAR_T');
    phase = assemParaStruct.('TR-DRPR_T');
    assemParaVectorStruct.('TR-COR_T') = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'TR-DRAR_A') && isfield(assemParaStruct, 'TR-DRPR_A')
    amp = assemParaStruct.('TR-DRAR_A');
    phase = assemParaStruct.('TR-DRPR_A');
    assemParaVectorStruct.('TR-COR_A') = convert2Dto3D(amp, phase);
end

% CR-EIR: N 和 L
if isfield(assemParaStruct, 'CR-TRAR_N') && isfield(assemParaStruct, 'CR-TRPR_N')
    amp = assemParaStruct.('CR-TRAR_N');
    phase = assemParaStruct.('CR-TRPR_N');
    assemParaVectorStruct.('CR-EIR_N') = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'CR-TRAR_L') && isfield(assemParaStruct, 'CR-TRPR_L')
    amp = assemParaStruct.('CR-TRAR_L');
    phase = assemParaStruct.('CR-TRPR_L');
    assemParaVectorStruct.('CR-EIR_L') = convert2Dto3D(amp, phase);
end

% CR-COR: N 和 L
if isfield(assemParaStruct, 'CR-DRAR_N') && isfield(assemParaStruct, 'CR-DRPR_N')
    amp = assemParaStruct.('CR-DRAR_N');
    phase = assemParaStruct.('CR-DRPR_N');
    assemParaVectorStruct.('CR-COR_N') = convert2Dto3D(amp, phase);
end
if isfield(assemParaStruct, 'CR-DRAR_L') && isfield(assemParaStruct, 'CR-DRPR_L')
    amp = assemParaStruct.('CR-DRAR_L');
    phase = assemParaStruct.('CR-DRPR_L');
    assemParaVectorStruct.('CR-COR_L') = convert2Dto3D(amp, phase);
end

% CRCMOR
if isfield(assemParaStruct, 'CRCMA') && isfield(assemParaStruct, 'CRCMP')
    amp = assemParaStruct.CRCMA;
    phase = assemParaStruct.CRCMP;
    assemParaVectorStruct.CRCMOR = convert2Dto3D(amp, phase);
end

% TRCMOR
if isfield(assemParaStruct, 'TRCMA') && isfield(assemParaStruct, 'TRCMP')
    amp = assemParaStruct.TRCMA;
    phase = assemParaStruct.TRCMP;
    assemParaVectorStruct.TRCMOR = convert2Dto3D(amp, phase);
end

% CRPAIIR
if isfield(assemParaStruct, 'CRPAIA') && isfield(assemParaStruct, 'CRPAIP')
    amp = assemParaStruct.CRPAIA;
    phase = assemParaStruct.CRPAIP;
    assemParaVectorStruct.CRPAIIR = convert2Dto3D(amp, phase);
end

% TRPAIIR
if isfield(assemParaStruct, 'TRPAIA') && isfield(assemParaStruct, 'TRPAIP')
    amp = assemParaStruct.TRPAIA;
    phase = assemParaStruct.TRPAIP;
    assemParaVectorStruct.TRPAIIR = convert2Dto3D(amp, phase);
end

end