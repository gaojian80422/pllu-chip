// PLLU-T1 MLIR Python bindings
// 通过 pybind11 暴露 PlluLow / PlluHigh Dialect 的核心操作给 Python

#include <pybind11/pybind11.h>
#include <pybind11/stl.h>

#include "mlir/IR/MLIRContext.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/IR/BuiltinAttributes.h"
#include "mlir/Parser/Parser.h"
#include "mlir/Support/LogicalResult.h"

#include "pllu/Dialect/PlluLow/PlluLowDialect.h"
#include "pllu/Dialect/PlluLow/PlluLowOps.h"
#include "pllu/Dialect/PlluHigh/PlluHighDialect.h"
#include "pllu/Dialect/PlluHigh/PlluHighOps.h"

// 注册 Func Dialect 用于 func.func 容器
#include "mlir/Dialect/Func/IR/FuncOps.h"

namespace py = pybind11;

// ============================================================
// MLIR Module 包装器
// 封装 MLIRContext + OwningOpRef<ModuleOp>，暴露给 Python
// ============================================================
struct PlluModule {
    mlir::MLIRContext ctx;
    mlir::OwningOpRef<mlir::ModuleOp> module;

    PlluModule() {
        // 注册 PlluLow、PlluHigh 和 Func Dialect
        ctx.getOrLoadDialect<pllu::pllu_low::PlluLowDialect>();
        ctx.getOrLoadDialect<pllu::pllu_high::PlluHighDialect>();
        ctx.getOrLoadDialect<mlir::func::FuncDialect>();
    }

    // 从 MLIR 文本 IR 字符串解析 Module
    // 成功返回 True，失败返回 False
    bool parse(const std::string& ir) {
        // 抑制解析过程中的诊断输出，避免污染 Python stderr
        mlir::ParserConfig config(&ctx);
        module = mlir::parseSourceString<mlir::ModuleOp>(
            llvm::StringRef(ir), config);
        return module.get() != nullptr;
    }

    // 将当前 Module 序列化为 MLIR 文本 IR 字符串
    std::string to_string() {
        if (!module) return "";
        std::string result;
        llvm::raw_string_ostream os(result);
        module->print(os);
        os.flush();
        return result;
    }

    // 遍历 Module 中所有 op，返回 op 名称列表（含 built-in op）
    std::vector<std::string> get_op_names() {
        std::vector<std::string> names;
        if (!module) return names;
        module->walk([&](mlir::Operation* op) {
            names.push_back(op->getName().getStringRef().str());
        });
        return names;
    }

    // 返回 Module 中 op 总数（含 built-in op）
    int get_op_count() {
        int count = 0;
        if (!module) return 0;
        module->walk([&](mlir::Operation* /*op*/) { count++; });
        return count;
    }

    // 判断 Module 是否已成功解析（非空）
    bool is_valid() const {
        return module.get() != nullptr;
    }

    // 获取指定名称的 op 上的 I32 属性值
    // op_name: 完整 op 名称（如 "pllu_low.load_imm"）
    // attr_name: 属性名（如 "dst", "imm"）
    // 返回 (found, value)
    py::object get_i32_attr(const std::string& op_name,
                            const std::string& attr_name) {
        if (!module) return py::none();
        py::object result = py::none();
        module->walk([&](mlir::Operation* op) {
            if (op->getName().getStringRef().str() == op_name) {
                if (auto attr = op->getAttrOfType<mlir::IntegerAttr>(attr_name)) {
                    result = py::int_(attr.getInt());
                    return mlir::WalkResult::interrupt();
                }
            }
            return mlir::WalkResult::advance();
        });
        return result;
    }

    // 获取指定名称的 op 上的 Str 属性值
    // 返回字符串，未找到则返回 None
    py::object get_str_attr(const std::string& op_name,
                            const std::string& attr_name) {
        if (!module) return py::none();
        py::object result = py::none();
        module->walk([&](mlir::Operation* op) {
            if (op->getName().getStringRef().str() == op_name) {
                if (auto attr = op->getAttrOfType<mlir::StringAttr>(attr_name)) {
                    result = py::str(attr.getValue().str());
                    return mlir::WalkResult::interrupt();
                }
            }
            return mlir::WalkResult::advance();
        });
        return result;
    }

    // 获取所有匹配指定 dialect 前缀的 op 名称（去重）
    std::vector<std::string> get_dialect_op_names(const std::string& dialect) {
        std::vector<std::string> names;
        std::set<std::string> seen;
        if (!module) return names;
        module->walk([&](mlir::Operation* op) {
            std::string name = op->getName().getStringRef().str();
            if (name.find(dialect + ".") == 0) {
                if (seen.insert(name).second) {
                    names.push_back(name);
                }
            }
        });
        return names;
    }
};

// ============================================================
// pybind11 模块定义
// ============================================================
PYBIND11_MODULE(pllu_mlir_ext, m) {
    m.doc() = "PLLU-T1 MLIR Python bindings — PlluLow + PlluHigh Dialect";

    py::class_<PlluModule>(m, "PlluModule")
        .def(py::init<>(), "创建 PLLU MLIR 上下文（自动注册 PlluLow/PlluHigh/Func Dialect）")
        .def("parse",
             &PlluModule::parse,
             py::arg("ir"),
             "从 MLIR 文本 IR 字符串解析 Module，成功返回 True")
        .def("to_string",
             &PlluModule::to_string,
             "将当前 Module 序列化为 MLIR 文本 IR 字符串")
        .def("get_op_names",
             &PlluModule::get_op_names,
             "返回 Module 中所有 op 名称列表（walk 顺序）")
        .def("get_op_count",
             &PlluModule::get_op_count,
             "返回 Module 中 op 总数")
        .def("is_valid",
             &PlluModule::is_valid,
             "检查 Module 是否已成功解析")
        .def("get_i32_attr",
             &PlluModule::get_i32_attr,
             py::arg("op_name"),
             py::arg("attr_name"),
             "获取指定 op 上的 I32 属性值，返回 int 或 None")
        .def("get_str_attr",
             &PlluModule::get_str_attr,
             py::arg("op_name"),
             py::arg("attr_name"),
             "获取指定 op 上的 Str 属性值，返回 str 或 None")
        .def("get_dialect_op_names",
             &PlluModule::get_dialect_op_names,
             py::arg("dialect"),
             "获取指定 dialect 下所有出现过的 op 名称（去重）");

    // 模块级版本信息
    m.attr("__version__") = "0.1.0";
    m.attr("__dialects__") = py::make_tuple("pllu_low", "pllu_high");
}
