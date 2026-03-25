function thisAssemParaVectorStruct = fun_DataVectorConversion(thisAssemParaStruct)
% fun_DataVectorConversion - 将 assemParaStruct 转换为 assemParaVectorStruct
%
% 输入参数:
%   thisAssemParaStruct - 结构体，包含构件和组件的原始参数
%
% 输出参数:
%   thisAssemParaVectorStruct - 结构体，存储转换后的构件和组件的不平衡/跳动等参数
%
% 说明:
%   该函数的相位系统与 assemParaStruct 结构体中的相位系统一致。
%   相位单位假设为度（degrees），使用 cosd 和 sind 进行转换。
%
%   字段说明:
%   - 与 thisAssemParaStruct 一致的字段直接引用。
%   - engineId: 发动机ID，字符串类型。
%   - isVibration: 是否振动，数值类型（2-未测量；1-振动超标；0-振动合格）。
%   - Cmo: 质心偏移，三维向量 [x,y,z]，基于 Cma 和 Cmp。
%   - Paii: 惯性主轴倾斜，三维向量 [x,y,z]，基于 Paia 和 Paip。
%   - Ei: 端面倾斜，三维向量 [x,y,z]，基于 Tra 和 Trp。
%   - Co: 柱面不同轴，三维向量 [x,y,z]，基于 Dra 和 Drp。
%   - TrEir: 涡轮转子端面倾斜真实测量值，三维向量 [x,y,z]，基于 TrTrar 和 TrTrpr。
%   - TrCor: 涡轮转子柱面不同轴真实测量值，三维向量 [x,y,z]，基于 TrDrar 和 TrDrpr。
%   - CrEir: 压气机转子端面倾斜真实测量值，三维向量 [x,y,z]，基于 CrTrar 和 CrTrpr。
%   - CrCor: 压气机转子柱面不同轴真实测量值，三维向量 [x,y,z]，基于 CrDrar 和 CrDrpr。
%   - Crcmor: 压气机转子质心偏移真实测量值，三维向量 [x,y,z]，基于 Crcma 和 Crcmp。
%   - Trcmor: 涡轮转子质心偏移真实测量值，三维向量 [x,y,z]，基于 Trcma 和 Trcmp。
%   - Crpaiir: 压气机转子惯性主轴倾斜真实测量值，三维向量 [x,y,z]，基于 Crpaia 和 Crpaip。
%   - Trpaiir: 涡轮转子惯性主轴倾斜真实测量值，三维向量 [x,y,z]，基于 Trpaia 和 Trpaip。
%
%   编号规则:
%   - 构件编号后缀，如 CMO1, CMO2 等；一二级盘为 _1。
%   - 三级盘轴 EI 和 CO 有 1F, 1R。
%   - TR 和 CR 有测量位置 T/A 或 N/L。

% 初始化输出结构体
thisAssemParaVectorStruct = struct();

% 直接引用的字段（假设 thisAssemParaStruct 有这些字段）
% 这里列出所有一致的字段，但由于未指定，假设复制所有非转换字段
% 用户说"与thisAssemParaStruct结构体中的字段名称一致的 可以直接引用"，但未列出具体哪些。
% 为了完整性，假设复制整个结构体，然后覆盖转换字段。
thisAssemParaVectorStruct = thisAssemParaStruct;

% 添加或覆盖特定字段
% engineId 和 isVibration 需要从输入或默认？查询中未指定来源，假设输入中有或添加默认。
% 假设 thisAssemParaStruct 有 engineId 和 isVibration，如果没有，需要添加。
if isfield(thisAssemParaStruct, 'engineId')
    thisAssemParaVectorStruct.engineId = thisAssemParaStruct.engineId;
else
    thisAssemParaVectorStruct.engineId = 'XXXXXX'; % 默认
end
if isfield(thisAssemParaStruct, 'isVibration')
    thisAssemParaVectorStruct.isVibration = thisAssemParaStruct.isVibration;
else
    thisAssemParaVectorStruct.isVibration = 2; % 默认未测量
end

% 转换函数：二维 [amplitude, phaseAngle] 到三维 [x, y, z]，z=0
convertTo3DVector = @(amplitude, phaseAngle) [amplitude * cosd(phaseAngle), amplitude * sind(phaseAngle), 0];

% 假设构件数量，基于描述，假设有 1,2,3 等
nComponents = 3; % 表示对象数量的变量以n作为前缀
% 对于一二级盘，编号 _1
% 三级盘轴 1F,1R
% 这里简化，假设有 fields 如 CMA1, CMP1 等

% Cmo: 质心偏移
for iComponent = 1:nComponents % 假设 1,2,3
    if isfield(thisAssemParaStruct, ['Cma', num2str(iComponent)]) && isfield(thisAssemParaStruct, ['Cmp', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['Cma', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['Cmp', num2str(iComponent)]);
        thisAssemParaVectorStruct.(['Cmo', num2str(iComponent)]) = convertTo3DVector(amplitude, phaseAngle);
    end
end
% 一二级盘 _1
if isfield(thisAssemParaStruct, 'Cma_1') && isfield(thisAssemParaStruct, 'Cmp_1')
    amplitude = thisAssemParaStruct.Cma_1;
    phaseAngle = thisAssemParaStruct.Cmp_1;
    thisAssemParaVectorStruct.Cmo_1 = convertTo3DVector(amplitude, phaseAngle);
end

% Paii: 惯性主轴倾斜
for iComponent = 1:nComponents
    if isfield(thisAssemParaStruct, ['Paia', num2str(iComponent)]) && isfield(thisAssemParaStruct, ['Paip', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['Paia', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['Paip', num2str(iComponent)]);
        thisAssemParaVectorStruct.(['Paii', num2str(iComponent)]) = convertTo3DVector(amplitude, phaseAngle);
    end
end
if isfield(thisAssemParaStruct, 'Paia_1') && isfield(thisAssemParaStruct, 'Paip_1')
    amplitude = thisAssemParaStruct.Paia_1;
    phaseAngle = thisAssemParaStruct.Paip_1;
    thisAssemParaVectorStruct.Paii_1 = convertTo3DVector(amplitude, phaseAngle);
end

% Ei: 端面倾斜
for iComponent = 1:nComponents
    if isfield(thisAssemParaStruct, ['Tra', num2str(iComponent)]) && isfield(thisAssemParaStruct, ['Trp', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['Tra', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['Trp', num2str(iComponent)]);
        thisAssemParaVectorStruct.(['Ei', num2str(iComponent)]) = convertTo3DVector(amplitude, phaseAngle);
    end
end
% 三级盘轴 1F,1R
if isfield(thisAssemParaStruct, 'Tra1F') && isfield(thisAssemParaStruct, 'Trp1F')
    amplitude = thisAssemParaStruct.Tra1F;
    phaseAngle = thisAssemParaStruct.Trp1F;
    thisAssemParaVectorStruct.Ei1F = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'Tra1R') && isfield(thisAssemParaStruct, 'Trp1R')
    amplitude = thisAssemParaStruct.Tra1R;
    phaseAngle = thisAssemParaStruct.Trp1R;
    thisAssemParaVectorStruct.Ei1R = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'Tra_1') && isfield(thisAssemParaStruct, 'Trp_1')
    amplitude = thisAssemParaStruct.Tra_1;
    phaseAngle = thisAssemParaStruct.Trp_1;
    thisAssemParaVectorStruct.Ei_1 = convertTo3DVector(amplitude, phaseAngle);
end

% Co: 柱面不同轴
for iComponent = 1:nComponents
    if isfield(thisAssemParaStruct, ['Dra', num2str(iComponent)]) && isfield(thisAssemParaStruct, ['Drp', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['Dra', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['Drp', num2str(iComponent)]);
        thisAssemParaVectorStruct.(['Co', num2str(iComponent)]) = convertTo3DVector(amplitude, phaseAngle);
    end
end
if isfield(thisAssemParaStruct, 'Dra1F') && isfield(thisAssemParaStruct, 'Drp1F')
    amplitude = thisAssemParaStruct.Dra1F;
    phaseAngle = thisAssemParaStruct.Drp1F;
    thisAssemParaVectorStruct.Co1F = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'Dra1R') && isfield(thisAssemParaStruct, 'Drp1R')
    amplitude = thisAssemParaStruct.Dra1R;
    phaseAngle = thisAssemParaStruct.Drp1R;
    thisAssemParaVectorStruct.Co1R = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'Dra_1') && isfield(thisAssemParaStruct, 'Drp_1')
    amplitude = thisAssemParaStruct.Dra_1;
    phaseAngle = thisAssemParaStruct.Drp_1;
    thisAssemParaVectorStruct.Co_1 = convertTo3DVector(amplitude, phaseAngle);
end

% TrEir: T 和 A
if isfield(thisAssemParaStruct, 'TrTrarT') && isfield(thisAssemParaStruct, 'TrTrprT')
    amplitude = thisAssemParaStruct.('TrTrarT');
    phaseAngle = thisAssemParaStruct.('TrTrprT');
    thisAssemParaVectorStruct.('TrEirT') = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'TrTrarA') && isfield(thisAssemParaStruct, 'TrTrprA')
    amplitude = thisAssemParaStruct.('TrTrarA');
    phaseAngle = thisAssemParaStruct.('TrTrprA');
    thisAssemParaVectorStruct.('TrEirA') = convertTo3DVector(amplitude, phaseAngle);
end

% TrCor: T 和 A
if isfield(thisAssemParaStruct, 'TrDrarT') && isfield(thisAssemParaStruct, 'TrDrprT')
    amplitude = thisAssemParaStruct.('TrDrarT');
    phaseAngle = thisAssemParaStruct.('TrDrprT');
    thisAssemParaVectorStruct.('TrCorT') = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'TrDrarA') && isfield(thisAssemParaStruct, 'TrDrprA')
    amplitude = thisAssemParaStruct.('TrDrarA');
    phaseAngle = thisAssemParaStruct.('TrDrprA');
    thisAssemParaVectorStruct.('TrCorA') = convertTo3DVector(amplitude, phaseAngle);
end

% CrEir: N 和 L
if isfield(thisAssemParaStruct, 'CrTrarN') && isfield(thisAssemParaStruct, 'CrTrprN')
    amplitude = thisAssemParaStruct.('CrTrarN');
    phaseAngle = thisAssemParaStruct.('CrTrprN');
    thisAssemParaVectorStruct.('CrEirN') = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'CrTrarL') && isfield(thisAssemParaStruct, 'CrTrprL')
    amplitude = thisAssemParaStruct.('CrTrarL');
    phaseAngle = thisAssemParaStruct.('CrTrprL');
    thisAssemParaVectorStruct.('CrEirL') = convertTo3DVector(amplitude, phaseAngle);
end

% CrCor: N 和 L
if isfield(thisAssemParaStruct, 'CrDrarN') && isfield(thisAssemParaStruct, 'CrDrprN')
    amplitude = thisAssemParaStruct.('CrDrarN');
    phaseAngle = thisAssemParaStruct.('CrDrprN');
    thisAssemParaVectorStruct.('CrCorN') = convertTo3DVector(amplitude, phaseAngle);
end
if isfield(thisAssemParaStruct, 'CrDrarL') && isfield(thisAssemParaStruct, 'CrDrprL')
    amplitude = thisAssemParaStruct.('CrDrarL');
    phaseAngle = thisAssemParaStruct.('CrDrprL');
    thisAssemParaVectorStruct.('CrCorL') = convertTo3DVector(amplitude, phaseAngle);
end

% Crcmor
if isfield(thisAssemParaStruct, 'Crcma') && isfield(thisAssemParaStruct, 'Crcmp')
    amplitude = thisAssemParaStruct.Crcma;
    phaseAngle = thisAssemParaStruct.Crcmp;
    thisAssemParaVectorStruct.Crcmor = convertTo3DVector(amplitude, phaseAngle);
end

% Trcmor
if isfield(thisAssemParaStruct, 'Trcma') && isfield(thisAssemParaStruct, 'Trcmp')
    amplitude = thisAssemParaStruct.Trcma;
    phaseAngle = thisAssemParaStruct.Trcmp;
    thisAssemParaVectorStruct.Trcmor = convertTo3DVector(amplitude, phaseAngle);
end

% Crpaiir
if isfield(thisAssemParaStruct, 'Crpaia') && isfield(thisAssemParaStruct, 'Crpaip')
    amplitude = thisAssemParaStruct.Crpaia;
    phaseAngle = thisAssemParaStruct.Crpaip;
    thisAssemParaVectorStruct.Crpaiir = convertTo3DVector(amplitude, phaseAngle);
end

% Trpaiir
if isfield(thisAssemParaStruct, 'Trpaia') && isfield(thisAssemParaStruct, 'Trpaip')
    amplitude = thisAssemParaStruct.Trpaia;
    phaseAngle = thisAssemParaStruct.Trpaip;
    thisAssemParaVectorStruct.Trpaiir = convertTo3DVector(amplitude, phaseAngle);
end

end