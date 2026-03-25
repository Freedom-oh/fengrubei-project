function test_fun_DataVectorConversion()
% test_fun_DataVectorConversion - 测试 fun_DataVectorConversion 函数的正确性
%
% 该测试函数创建示例 assemParaStruct，调用 fun_DataVectorConversion，
% 并验证输出 assemParaVectorStruct 的字段是否正确转换。

% 创建示例 assemParaStruct
assemParaStruct = struct();
assemParaStruct.engineId = 'XXXXXX-2';
assemParaStruct.isVibration = 0;

% 添加一些示例字段
assemParaStruct.Cma1 = 1.0; % mm
assemParaStruct.Cmp1 = 45;  % degrees
assemParaStruct.Paia1 = 0.5;
assemParaStruct.Paip1 = 90;
assemParaStruct.Tra1 = 0.2;
assemParaStruct.Trp1 = 30;
assemParaStruct.Dra1 = 0.3;
assemParaStruct.Drp1 = 60;

% 一二级盘
assemParaStruct.Cma_1 = 0.8;
assemParaStruct.Cmp_1 = 120;

% 三级盘轴
assemParaStruct.Tra1F = 0.4;
assemParaStruct.Trp1F = 15;
assemParaStruct.Dra1R = 0.6;
assemParaStruct.Drp1R = 75;

% TR 和 CR
assemParaStruct.('TrTrarT') = 0.7;
assemParaStruct.('TrTrprT') = 45;
assemParaStruct.('CrDrarN') = 0.9;
assemParaStruct.('CrDrprN') = 135;

assemParaStruct.Crcma = 1.1;
assemParaStruct.Crcmp = 180;
assemParaStruct.Trpaia = 0.2;
assemParaStruct.Trpaip = 270;

% 调用函数
assemParaVectorStruct = fun_DataVectorConversion(assemParaStruct);

% 验证直接引用的字段
assert(strcmp(assemParaVectorStruct.engineId, 'XXXXXX-2'), 'engineId mismatch');
assert(assemParaVectorStruct.isVibration == 0, 'isVibration mismatch');

% 验证转换
% Cmo1: [1*cosd(45), 1*sind(45), 0] ≈ [0.7071, 0.7071, 0]
expected_Cmo1 = [1*cosd(45), 1*sind(45), 0];
assert(all(abs(assemParaVectorStruct.Cmo1 - expected_Cmo1) < 1e-4), 'Cmo1 conversion error');

% Paii1
expected_Paii1 = [0.5*cosd(90), 0.5*sind(90), 0];
assert(all(abs(assemParaVectorStruct.Paii1 - expected_Paii1) < 1e-4), 'Paii1 conversion error');

% Ei1
expected_Ei1 = [0.2*cosd(30), 0.2*sind(30), 0];
assert(all(abs(assemParaVectorStruct.Ei1 - expected_Ei1) < 1e-4), 'Ei1 conversion error');

% Co1
expected_Co1 = [0.3*cosd(60), 0.3*sind(60), 0];
assert(all(abs(assemParaVectorStruct.Co1 - expected_Co1) < 1e-4), 'Co1 conversion error');

% Cmo_1
expected_Cmo_1 = [0.8*cosd(120), 0.8*sind(120), 0];
assert(all(abs(assemParaVectorStruct.Cmo_1 - expected_Cmo_1) < 1e-4), 'Cmo_1 conversion error');

% Ei1F
expected_Ei1F = [0.4*cosd(15), 0.4*sind(15), 0];
assert(all(abs(assemParaVectorStruct.Ei1F - expected_Ei1F) < 1e-4), 'Ei1F conversion error');

% Co1R
expected_Co1R = [0.6*cosd(75), 0.6*sind(75), 0];
assert(all(abs(assemParaVectorStruct.Co1R - expected_Co1R) < 1e-4), 'Co1R conversion error');

% TrEirT
expected_TrEirT = [0.7*cosd(45), 0.7*sind(45), 0];
assert(all(abs(assemParaVectorStruct.('TrEirT') - expected_TrEirT) < 1e-4), 'TrEirT conversion error');

% CrCorN
expected_CrCorN = [0.9*cosd(135), 0.9*sind(135), 0];
assert(all(abs(assemParaVectorStruct.('CrCorN') - expected_CrCorN) < 1e-4), 'CrCorN conversion error');

% Crcmor
expected_Crcmor = [1.1*cosd(180), 1.1*sind(180), 0];
assert(all(abs(assemParaVectorStruct.Crcmor - expected_Crcmor) < 1e-4), 'Crcmor conversion error');

% Trpaiir
expected_Trpaiir = [0.2*cosd(270), 0.2*sind(270), 0];
assert(all(abs(assemParaVectorStruct.Trpaiir - expected_Trpaiir) < 1e-4), 'Trpaiir conversion error');

% 如果所有断言通过，输出成功
disp('All tests passed!');

end