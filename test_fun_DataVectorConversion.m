function test_fun_DataVectorConversion()
% test_fun_DataVectorConversion - 测试 fun_DataVectorConversion 函数的正确性
%
% 该测试函数创建示例 assemParaStruct，调用 fun_DataVectorConversion，
% 并验证输出 assemParaVectorStruct 的字段是否正确转换。

% 创建示例 assemParaStruct
assemParaStruct = struct();
assemParaStruct.engineID = 'XXXXXX-2';
assemParaStruct.isVibration = 0;

% 添加一些示例字段
assemParaStruct.CMA1 = 1.0; % mm
assemParaStruct.CMP1 = 45;  % degrees
assemParaStruct.PAIA1 = 0.5;
assemParaStruct.PAIP1 = 90;
assemParaStruct.TRA1 = 0.2;
assemParaStruct.TRP1 = 30;
assemParaStruct.DRA1 = 0.3;
assemParaStruct.DRP1 = 60;

% 一二级盘
assemParaStruct.CMA_1 = 0.8;
assemParaStruct.CMP_1 = 120;

% 三级盘轴
assemParaStruct.TRA1F = 0.4;
assemParaStruct.TRP1F = 15;
assemParaStruct.DRA1R = 0.6;
assemParaStruct.DRP1R = 75;

% TR 和 CR
assemParaStruct.('TR-TRAR_T') = 0.7;
assemParaStruct.('TR-TRPR_T') = 45;
assemParaStruct.('CR-DRAR_N') = 0.9;
assemParaStruct.('CR-DRPR_N') = 135;

assemParaStruct.CRCMA = 1.1;
assemParaStruct.CRCMP = 180;
assemParaStruct.TRPAIA = 0.2;
assemParaStruct.TRPAIP = 270;

% 调用函数
assemParaVectorStruct = fun_DataVectorConversion(assemParaStruct);

% 验证直接引用的字段
assert(strcmp(assemParaVectorStruct.engineID, 'XXXXXX-2'), 'engineID mismatch');
assert(assemParaVectorStruct.isVibration == 0, 'isVibration mismatch');

% 验证转换
% CMO1: [1*cosd(45), 1*sind(45), 0] ≈ [0.7071, 0.7071, 0]
expected_CMO1 = [1*cosd(45), 1*sind(45), 0];
assert(all(abs(assemParaVectorStruct.CMO1 - expected_CMO1) < 1e-4), 'CMO1 conversion error');

% PAII1
expected_PAII1 = [0.5*cosd(90), 0.5*sind(90), 0];
assert(all(abs(assemParaVectorStruct.PAII1 - expected_PAII1) < 1e-4), 'PAII1 conversion error');

% EI1
expected_EI1 = [0.2*cosd(30), 0.2*sind(30), 0];
assert(all(abs(assemParaVectorStruct.EI1 - expected_EI1) < 1e-4), 'EI1 conversion error');

% CO1
expected_CO1 = [0.3*cosd(60), 0.3*sind(60), 0];
assert(all(abs(assemParaVectorStruct.CO1 - expected_CO1) < 1e-4), 'CO1 conversion error');

% CMO_1
expected_CMO_1 = [0.8*cosd(120), 0.8*sind(120), 0];
assert(all(abs(assemParaVectorStruct.CMO_1 - expected_CMO_1) < 1e-4), 'CMO_1 conversion error');

% EI1F
expected_EI1F = [0.4*cosd(15), 0.4*sind(15), 0];
assert(all(abs(assemParaVectorStruct.EI1F - expected_EI1F) < 1e-4), 'EI1F conversion error');

% CO1R
expected_CO1R = [0.6*cosd(75), 0.6*sind(75), 0];
assert(all(abs(assemParaVectorStruct.CO1R - expected_CO1R) < 1e-4), 'CO1R conversion error');

% TR-EIR_T
expected_TR_EIR_T = [0.7*cosd(45), 0.7*sind(45), 0];
assert(all(abs(assemParaVectorStruct.('TR-EIR_T') - expected_TR_EIR_T) < 1e-4), 'TR-EIR_T conversion error');

% CR-COR_N
expected_CR_COR_N = [0.9*cosd(135), 0.9*sind(135), 0];
assert(all(abs(assemParaVectorStruct.('CR-COR_N') - expected_CR_COR_N) < 1e-4), 'CR-COR_N conversion error');

% CRCMOR
expected_CRCMOR = [1.1*cosd(180), 1.1*sind(180), 0];
assert(all(abs(assemParaVectorStruct.CRCMOR - expected_CRCMOR) < 1e-4), 'CRCMOR conversion error');

% TRPAIIR
expected_TRPAIIR = [0.2*cosd(270), 0.2*sind(270), 0];
assert(all(abs(assemParaVectorStruct.TRPAIIR - expected_TRPAIIR) < 1e-4), 'TRPAIIR conversion error');

% 如果所有断言通过，输出成功
disp('All tests passed!');

end