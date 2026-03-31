function thisAssemParaVectorStruct = fun_DataVectorConversion(thisAssemParaStruct)
% fun_DataVectorConversion - 将原本二维的不平衡/跳动的幅值-相位值变为三维的向量形式
%   使得可以通过变换矩阵对上述向量进行空间位置变换，从而便于后续计算。
%
% 输入参数:
%   thisAssemParaStruct - 结构体，包含构件和组件的原始参数，字段名如下：
%       engineID：发动机ID，字符串类型，例如'XXXXXX'、'XXXXXX-2'、'XXXXXX-3'等。
%       CMA/CMP：Center of Mass (Offset) Amplitude/Phase，质心偏移幅值（单位mm）和相位（单位°）。
%       - 字段名称后需增加构件编号后缀，例如'CMA1'、'CMA2'、'CMA3'等。
%       PAIA/PAIP：Principal Axis of Inertia (Inclination) Amplitude/Phase
%       惯性主轴倾斜幅值（单位rad）和相位（单位°）。
%       - 字段名称后需增加构件编号后缀，例如'PAIA1'、'PAIA2'、'PAIA3'等。
%       TRA/TRP：Total Runout Amplitude/Phase，端面跳动幅值（单位mm）和相位（单位°）。
%       - 字段名称后需增加构件编号后缀，例如'TRA2'、'TRA3'等。
%       - 对于三级盘轴，因为其后侧有前向/后向两处端面，因此编号包括`1F`、`1R`；对于一二级盘，其编号为`_1`。
%       DRA/DRP：Diameter Runout Amplitude/Phase，柱面跳动幅值（单位mm）和相位（单位°）。
%       - 字段名称后需增加构件编号后缀，例如'DRA2'、'DRA3'等。
%       - 对于三级盘轴，因为其后侧有前向/后向两处端面，因此编号包括`1F`、`1R`；对于一二级盘，其编号为`_1`。
%       isVibration：是否振动，数值类型，表示构件是否振动（2-未测量；1-振动超标；0-振动合格）。
%       TR-TRAR/TR-TRPR：Turbine Rotor -测量位置- Total Runout Amplitude/Phase Real
%       - 涡轮转子组装过程中，涡轮盘后端面跳动幅值（单位mm）和相位（单位°）真实测量结果。
%       - 其中，`-测量位置-`包括`T`(Turbine Disk，涡轮盘)和`A`(Axis，后轴)。
%       TR-DRAR/TR-DRPR：Turbine Rotor -测量位置- Total Diameter Runout Amplitude/Phase Real
%       - 涡轮转子组装过程中，涡轮盘后柱面跳动幅值（单位mm）和相位（单位°）真实测量结果。
%       - 其中，`-测量位置-`包括`T`(Turbine Disk，涡轮盘)和`A`(Axis，后轴)。
%       CR-CRAR/CR-CRPR：Compressor Rotor -测量位置- Total Runout Amplitude/Phase Real
%       - 压气机转子组装过程中，压气机盘后端面跳动幅值（单位mm）和相位（单位°）真实测量结果。
%       - 其中，`-测量位置-`包括`N`(Nineth Disk，四九级盘)和`L`(Labyrinth，篦齿盘)。
%       CR-DRAR/CR-DRPR：Compressor Rotor -测量位置- Total Diameter Runout Amplitude/Phase Real
%       - 压气机转子组装过程中，压气机盘后柱面跳动幅值（单位mm）和相位（单位°）真实测量结果。
%       - 其中，`-测量位置-`包括`N`(Nineth Disk，四九级盘)和`L`(Labyrinth，篦齿盘)。
%       CRPAIAR/CRPAIPR：Compressor Rotor Principal Axis of Inertia Inclination Amplitude/Phase Real
%       - 压气机转子惯性主轴倾斜幅值（单位rad）和相位（单位°）真实测量结果。
%       TRPAIAR/TRPAIPR：Turbo Rotor Principal Axis of Inertia Inclination Amplitude/Phase Real
%       - 涡轮转子惯性主轴倾斜幅值（单位rad）和相位（单位°）真实测量结果。

% 输出参数: % ! 我建议涉及到简写的字段名都用大写字母，因为我在issue里面都是用大写字母来写的
%   thisAssemParaVectorStruct - 结构体，存储转换后的构件和组件的不平衡/跳动等参数，字段名如下：
%       - 与 thisAssemParaStruct 一致的字段直接引用，例如 engineID、isVibration 等。
%       - engineID: 发动机ID，字符串类型。
%       - isVibration: 是否振动，数值类型（2-未测量；1-振动超标；0-振动合格）。
%       - CMO: 质心偏移，三维向量 [x,y,z]，基于 CMA 和 CMP。
%       - PAII: 惯性主轴倾斜，三维向量 [x,y,z]，基于 PAIA 和 PAIP。
%       - EI: 端面倾斜，三维向量 [x,y,z]，基于 TRA 和 TRP。
%       - CO: 柱面不同轴，三维向量 [x,y,z]，基于 DRA 和 DRP。
%       - TR-EIR: 涡轮转子端面倾斜真实测量值，三维向量 [x,y,z]，基于 TR-TRAR 和 TR-TRPR。'-' 对应T/A
%       - TR-COR: 涡轮转子柱面不同轴真实测量值，三维向量 [x,y,z]，基于 TR-DRAR 和 TR-DRPR。'-' 对应T/A
%       - CR-EIR: 压气机转子端面倾斜真实测量值，三维向量 [x,y,z]，基于 CR-CRAR 和 CR-CRPR。'-' 对应N/L
%       - CR-COR: 压气机转子柱面不同轴真实测量值，三维向量 [x,y,z]，基于 CR-DRAR 和 CR-DRPR。'-' 对应N/L
%       - CRCMOR: 压气机转子质心偏移真实测量值，三维向量 [x,y,z]，基于 CRCMA 和 CRCMP。
%       - TRCMOR: 涡轮转子质心偏移真实测量值，三维向量 [x,y,z]，基于 TRCMA 和 TRCMP。
%       - CRPAIIR: 压气机转子惯性主轴倾斜真实测量值，三维向量 [x,y,z]，基于 CRPAIAR 和 CRPAIPR。
%       - TRPAIIR: 涡轮转子惯性主轴倾斜真实测量值，三维向量 [x,y,z]，基于 TRPAIAR 和 TRPAIPR。
%
% 输出参数补充说明:
%   该函数的相位系统与 assemParaStruct 结构体中的相位系统一致。
%   相位单位假设为度（degrees），使用 cosd 和 sind 进行转换。
%   编号规则:
%       - 构件编号后缀，如 CMO1, CMO2 等；一二级盘为 _1。
%       - 三级盘轴 EI 和 CO 有 1F, 1R。对应后止口前侧端面和后侧端面。
%       - TR 和 CR 有测量位置 T/A 或 N/L。其中：T-涡轮盘后，A-后轴；N-四九级盘后，L-篦齿盘后。

% 初始化输出结构体
% 不直接复制整个 thisAssemParaStruct，避免未转换字段混入输出结果，降低后续维护和出错风险。
thisAssemParaVectorStruct = struct();

%% 传递相同字段（engineID和isVibration）

% 仅保留需要直接传递的基础字段；若缺失则赋默认值。
if isfield(thisAssemParaStruct, 'engineID')
    thisAssemParaVectorStruct.engineID = thisAssemParaStruct.engineID;
else
    thisAssemParaVectorStruct.engineID = 'NotGetEngineID'; % 默认未获得发动机编号
end
if isfield(thisAssemParaStruct, 'isVibration')
    thisAssemParaVectorStruct.isVibration = thisAssemParaStruct.isVibration;
else
    thisAssemParaVectorStruct.isVibration = 2; % 默认未测量
end

%% 定义转换函数（匿名函数）

% 转换函数：将二维的幅值-相位值 [amplitude, phaseAngle] 转换为三维的向量 [x, y, z]
% 对于质心偏移/柱面不同轴，z 表示对应平面高度；对于惯性主轴倾斜/端面倾斜，z = 1。
convertTo3DVector = @(amplitude, phaseAngle, zValue) ...
    [amplitude * cosd(phaseAngle), amplitude * sind(phaseAngle), zValue];

% 获取常量参数，用于确定各质心平面和测量平面的 z 坐标
constantStruct = localGetConstantStruct();

% 默认 z 坐标设置：
%   - CMO/CO 优先通过 GetConstant 获取对应平面高度，未获取到时回退为 0；
%   - PAII/EI 及对应真实测量倾斜量按单位方向处理，z = 1；
%   - 压气机转子/涡轮转子组件质心位置优先按质量-质心加权计算，未获取到时回退为 0。
defaultZGeometry = 0;
defaultZRotorCMO = 0;
zPAII = 1;
zEI = 1;

%% 转化不同字段（CMO、PAII、EI、CO等）

nComponents = 8; % 表示对象数量的变量以n作为前缀
% 一共有8个构件，因此nComponents = 8。
% 对于一二级盘，编号 _1
% 三级盘轴 1F,1R
% 这里简化，假设有 fields 如 CMA1, CMP1 等

%% 转化形成CMO/PAII字段

% CMO: 质心偏移（一般构件）
for iComponent = 1:nComponents % 假设 1,2,3
    if isfield(thisAssemParaStruct, ['CMA', num2str(iComponent)]) &&...
            isfield(thisAssemParaStruct, ['CMP', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['CMA', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['CMP', num2str(iComponent)]);
        zValue = localGetPlaneHeight(constantStruct, 'CMO', num2str(iComponent), defaultZGeometry);
        thisAssemParaVectorStruct.(['CMO', num2str(iComponent)]) = ...
            convertTo3DVector(amplitude, phaseAngle, zValue);
    end
end
% 一二级盘 _1
if isfield(thisAssemParaStruct, 'CMA_1') &&...
        isfield(thisAssemParaStruct, 'CMP_1')
    amplitude = thisAssemParaStruct.CMA_1;
    phaseAngle = thisAssemParaStruct.CMP_1;
    zValue = localGetPlaneHeight(constantStruct, 'CMO', '_1', defaultZGeometry);
    thisAssemParaVectorStruct.CMO_1 = convertTo3DVector(amplitude, phaseAngle, zValue);
end

% PAII: 惯性主轴倾斜（一般构件）
for iComponent = 1:nComponents
    if isfield(thisAssemParaStruct, ['PAIA', num2str(iComponent)]) &&...
            isfield(thisAssemParaStruct, ['PAIP', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['PAIA', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['PAIP', num2str(iComponent)]);
        thisAssemParaVectorStruct.(['PAII', num2str(iComponent)]) = ...
            convertTo3DVector(amplitude, phaseAngle, zPAII);
    end
end
% 一二级盘 _1
if isfield(thisAssemParaStruct, 'PAIA_1') && isfield(thisAssemParaStruct, 'PAIP_1')
    amplitude = thisAssemParaStruct.PAIA_1;
    phaseAngle = thisAssemParaStruct.PAIP_1;
    thisAssemParaVectorStruct.PAII_1 = convertTo3DVector(amplitude, phaseAngle, zPAII);
end

%% 转化形成EI/CO字段

% EI: 端面倾斜（一般构件）
for iComponent = 1:nComponents
    if isfield(thisAssemParaStruct, ['TRA', num2str(iComponent)]) &&...
            isfield(thisAssemParaStruct, ['TRP', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['TRA', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['TRP', num2str(iComponent)]);
        thisAssemParaVectorStruct.(['EI', num2str(iComponent)]) = ...
            convertTo3DVector(amplitude, phaseAngle, zEI);
    end
end
% 三级盘轴 1F,1R
if isfield(thisAssemParaStruct, 'TRA1F') &&...
        isfield(thisAssemParaStruct, 'TRP1F')
    amplitude = thisAssemParaStruct.TRA1F;
    phaseAngle = thisAssemParaStruct.TRP1F;
    thisAssemParaVectorStruct.EI1F = convertTo3DVector(amplitude, phaseAngle, zEI);
end
if isfield(thisAssemParaStruct, 'TRA1R') &&...
        isfield(thisAssemParaStruct, 'TRP1R')
    amplitude = thisAssemParaStruct.TRA1R;
    phaseAngle = thisAssemParaStruct.TRP1R;
    thisAssemParaVectorStruct.EI1R = convertTo3DVector(amplitude, phaseAngle, zEI);
end
% if isfield(thisAssemParaStruct, 'TRA_1') &&... % ! 一二级盘没有端面倾斜，因为它不连接其他部件，这部分代码都删掉
%         isfield(thisAssemParaStruct, 'TRP_1')
%     amplitude = thisAssemParaStruct.TRA_1;
%     phaseAngle = thisAssemParaStruct.TRP_1;
%     thisAssemParaVectorStruct.EI_1 = convertTo3DVector(amplitude, phaseAngle);
% end

% CO: 柱面不同轴（一般构件）
for iComponent = 1:nComponents
    if isfield(thisAssemParaStruct, ['DRA', num2str(iComponent)]) &&...
            isfield(thisAssemParaStruct, ['DRP', num2str(iComponent)])
        amplitude = thisAssemParaStruct.(['DRA', num2str(iComponent)]);
        phaseAngle = thisAssemParaStruct.(['DRP', num2str(iComponent)]);
        zValue = localGetPlaneHeight(constantStruct, 'CO', num2str(iComponent), defaultZGeometry);
        thisAssemParaVectorStruct.(['CO', num2str(iComponent)]) = ...
            convertTo3DVector(amplitude, phaseAngle, zValue);
    end
end
% 三级盘轴 1F,1R
if isfield(thisAssemParaStruct, 'DRA1F') && isfield(thisAssemParaStruct, 'DRP1F')
    amplitude = thisAssemParaStruct.DRA1F;
    phaseAngle = thisAssemParaStruct.DRP1F;
    zValue = localGetPlaneHeight(constantStruct, 'CO', '1F', defaultZGeometry);
    thisAssemParaVectorStruct.CO1F = convertTo3DVector(amplitude, phaseAngle, zValue);
end
if isfield(thisAssemParaStruct, 'DRA1R') && isfield(thisAssemParaStruct, 'DRP1R')
    amplitude = thisAssemParaStruct.DRA1R;
    phaseAngle = thisAssemParaStruct.DRP1R;
    zValue = localGetPlaneHeight(constantStruct, 'CO', '1R', defaultZGeometry);
    thisAssemParaVectorStruct.CO1R = convertTo3DVector(amplitude, phaseAngle, zValue);
end
% if isfield(thisAssemParaStruct, 'DRA_1') && isfield(thisAssemParaStruct, 'DRP_1') % ! 一二级盘没有柱面不同轴，因为它不连接其他部件，这部分代码都删掉
%     amplitude = thisAssemParaStruct.DRA_1;
%     phaseAngle = thisAssemParaStruct.DRP_1;
%     thisAssemParaVectorStruct.CO_1 = convertTo3DVector(amplitude, phaseAngle);
% end

%% 转化形成TR-EIR/TR-COR字段

% TR-EIR: 当位置为涡轮（T）时
if isfield(thisAssemParaStruct, 'TRTTRAR') && isfield(thisAssemParaStruct, 'TRTTRPR')
    amplitude = thisAssemParaStruct.('TRTTRAR');
    phaseAngle = thisAssemParaStruct.('TRTTRPR');
    thisAssemParaVectorStruct.('TRTEIR') = convertTo3DVector(amplitude, phaseAngle, zEI);
end
% TR-EIR: 当位置为后轴（A）时
if isfield(thisAssemParaStruct, 'TRATRAR') && isfield(thisAssemParaStruct, 'TRATRPR')
    amplitude = thisAssemParaStruct.('TRATRAR');
    phaseAngle = thisAssemParaStruct.('TRATRPR');
    thisAssemParaVectorStruct.('TRAEIR') = convertTo3DVector(amplitude, phaseAngle, zEI);
end

% TR-COR: 当位置为涡轮（T）时
if isfield(thisAssemParaStruct, 'TRTDRAR') && isfield(thisAssemParaStruct, 'TRTDRPR')
    amplitude = thisAssemParaStruct.('TRTDRAR');
    phaseAngle = thisAssemParaStruct.('TRTDRPR');
    zValue = localGetPlaneHeight(constantStruct, 'CO', 'TRT', defaultZGeometry);
    thisAssemParaVectorStruct.('TRTCOR') = convertTo3DVector(amplitude, phaseAngle, zValue);
end
% TR-COR: 当位置为后轴（A）时
if isfield(thisAssemParaStruct, 'TRADRAR') && isfield(thisAssemParaStruct, 'TRADRPR')
    amplitude = thisAssemParaStruct.('TRADRAR');
    phaseAngle = thisAssemParaStruct.('TRADRPR');
    zValue = localGetPlaneHeight(constantStruct, 'CO', 'TRA', defaultZGeometry);
    thisAssemParaVectorStruct.('TRACOR') = convertTo3DVector(amplitude, phaseAngle, zValue);
end

%% 转化形成CR-EIR/CR-COR字段

% CR-EIR: 当位置为四九级盘（N）时
if isfield(thisAssemParaStruct, 'CRNCRAR') && isfield(thisAssemParaStruct, 'CRNCRPR')
    amplitude = thisAssemParaStruct.('CRNCRAR');
    phaseAngle = thisAssemParaStruct.('CRNCRPR');
    thisAssemParaVectorStruct.('CRNEIR') = convertTo3DVector(amplitude, phaseAngle, zEI);
end
% CR-EIR: 当位置为篦齿盘（L）时
if isfield(thisAssemParaStruct, 'CRLCRAR') && isfield(thisAssemParaStruct, 'CRLCRPR')
    amplitude = thisAssemParaStruct.('CRLCRAR');
    phaseAngle = thisAssemParaStruct.('CRLCRPR');
    thisAssemParaVectorStruct.('CRLEIR') = convertTo3DVector(amplitude, phaseAngle, zEI);
end

% CR-COR: 当位置为四九级盘（N）时
if isfield(thisAssemParaStruct, 'CRNDRAR') && isfield(thisAssemParaStruct, 'CRNDRPR')
    amplitude = thisAssemParaStruct.('CRNDRAR');
    phaseAngle = thisAssemParaStruct.('CRNDRPR');
    zValue = localGetPlaneHeight(constantStruct, 'CO', 'CRN', defaultZGeometry);
    thisAssemParaVectorStruct.('CRNCOR') = convertTo3DVector(amplitude, phaseAngle, zValue);
end
% CR-COR: 当位置为篦齿盘（L）时
if isfield(thisAssemParaStruct, 'CRLDRAR') && isfield(thisAssemParaStruct, 'CRLDRPR')
    amplitude = thisAssemParaStruct.('CRLDRAR');
    phaseAngle = thisAssemParaStruct.('CRLDRPR');
    zValue = localGetPlaneHeight(constantStruct, 'CO', 'CRL', defaultZGeometry);
    thisAssemParaVectorStruct.('CRLCOR') = convertTo3DVector(amplitude, phaseAngle, zValue);
end

%% 转化形成CRCMOR/TRCMOR字段

% CRCMOR
if isfield(thisAssemParaStruct, 'CRCMA') && isfield(thisAssemParaStruct, 'CRCMP')
    amplitude = thisAssemParaStruct.CRCMA;
    phaseAngle = thisAssemParaStruct.CRCMP;
    zValue = localGetRotorCentroidZ(constantStruct, 'CR', defaultZRotorCMO);
    thisAssemParaVectorStruct.CRCMOR = convertTo3DVector(amplitude, phaseAngle, zValue);
end

% TRCMOR
if isfield(thisAssemParaStruct, 'TRCMA') && isfield(thisAssemParaStruct, 'TRCMP')
    amplitude = thisAssemParaStruct.TRCMA;
    phaseAngle = thisAssemParaStruct.TRCMP;
    zValue = localGetRotorCentroidZ(constantStruct, 'TR', defaultZRotorCMO);
    thisAssemParaVectorStruct.TRCMOR = convertTo3DVector(amplitude, phaseAngle, zValue);
end

%% 转化形成CRPAIIR/TRPAIIR字段

% CRPAIIR
if isfield(thisAssemParaStruct, 'CRPAIAR') && isfield(thisAssemParaStruct, 'CRPAIPR')
    amplitude = thisAssemParaStruct.CRPAIAR;
    phaseAngle = thisAssemParaStruct.CRPAIPR;
    thisAssemParaVectorStruct.CRPAIIR = convertTo3DVector(amplitude, phaseAngle, zPAII);
end

% TRPAIIR
if isfield(thisAssemParaStruct, 'TRPAIAR') && isfield(thisAssemParaStruct, 'TRPAIPR')
    amplitude = thisAssemParaStruct.TRPAIAR;
    phaseAngle = thisAssemParaStruct.TRPAIPR;
    thisAssemParaVectorStruct.TRPAIIR = convertTo3DVector(amplitude, phaseAngle, zPAII);
end

end

function constantStruct = localGetConstantStruct()
% localGetConstantStruct - 安全获取 GetConstant 返回的常量结构体
constantStruct = struct();

if exist('GetConstant', 'file') ~= 2
    return;
end

try
    thisConstantStruct = GetConstant();
    if isstruct(thisConstantStruct)
        constantStruct = thisConstantStruct;
    end
catch
    constantStruct = struct();
end
end

function zValue = localGetPlaneHeight(constantStruct, quantityTag, positionKey, defaultValue)
% localGetPlaneHeight - 根据字段类别和位置标识获取 z 坐标
zValue = defaultValue;

if isempty(constantStruct) || ~isstruct(constantStruct)
    return;
end

upperTag = upper(quantityTag);
upperKey = upper(positionKey);
fieldCandidates = {
    ['z', upperTag, upperKey], ...
    [upperTag, 'Z', upperKey], ...
    [upperTag, upperKey, 'Z'], ...
    [upperTag, 'PlaneZ', upperKey], ...
    [upperTag, upperKey, 'PlaneZ'], ...
    ['z', upperKey], ...
    [upperKey, 'Z']};

for iCandidate = 1:numel(fieldCandidates)
    [isFound, fieldValue] = localGetFieldIgnoreCase(constantStruct, fieldCandidates{iCandidate});
    if isFound && isnumeric(fieldValue) && isscalar(fieldValue)
        zValue = fieldValue;
        return;
    end
end
end

function zValue = localGetRotorCentroidZ(constantStruct, rotorTag, defaultValue)
% localGetRotorCentroidZ - 优先按质量-质心加权计算转子组件质心 z 坐标
zValue = defaultValue;

if isempty(constantStruct) || ~isstruct(constantStruct)
    return;
end

upperTag = upper(rotorTag);
directCandidates = {
    ['z', upperTag, 'CMOR'], ...
    [upperTag, 'CMORZ'], ...
    [upperTag, 'CMOZ'], ...
    ['z', upperTag, 'Centroid'], ...
    [upperTag, 'CentroidZ']};

for iCandidate = 1:numel(directCandidates)
    [isFound, fieldValue] = localGetFieldIgnoreCase(constantStruct, directCandidates{iCandidate});
    if isFound && isnumeric(fieldValue) && isscalar(fieldValue)
        zValue = fieldValue;
        return;
    end
end

massCandidates = {
    [upperTag, 'MassList'], ...
    [upperTag, 'Mass'], ...
    [upperTag, 'ComponentMass'], ...
    [upperTag, 'MassArray']};
zCandidates = {
    [upperTag, 'CMOZList'], ...
    [upperTag, 'CMOZ'], ...
    [upperTag, 'CentroidZList'], ...
    [upperTag, 'CentroidZ'], ...
    [upperTag, 'ZArray']};

massValues = localGetNumericFieldByCandidates(constantStruct, massCandidates);
zValues = localGetNumericFieldByCandidates(constantStruct, zCandidates);

if ~isempty(massValues) && ~isempty(zValues) && numel(massValues) == numel(zValues)
    totalMass = sum(massValues(:));
    if totalMass ~= 0
        zValue = sum(massValues(:) .* zValues(:)) / totalMass;
    end
end
end

function numericValue = localGetNumericFieldByCandidates(structData, candidateNames)
% localGetNumericFieldByCandidates - 按候选字段名提取数值
numericValue = [];

for iCandidate = 1:numel(candidateNames)
    [isFound, fieldValue] = localGetFieldIgnoreCase(structData, candidateNames{iCandidate});
    if isFound && isnumeric(fieldValue)
        numericValue = fieldValue;
        return;
    end
end
end

function [isFound, fieldValue] = localGetFieldIgnoreCase(structData, targetName)
% localGetFieldIgnoreCase - 忽略大小写读取结构体字段
isFound = false;
fieldValue = [];

if ~isstruct(structData)
    return;
end

fieldNames = fieldnames(structData);
matchIndex = find(strcmpi(fieldNames, targetName), 1);
if ~isempty(matchIndex)
    isFound = true;
    fieldValue = structData.(fieldNames{matchIndex});
end
end