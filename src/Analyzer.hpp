#pragma once
#include "Common.hpp"
#include <libopenmpt/libopenmpt.h>
namespace ss {struct Analysis{std::string title;int orders{},patterns{},channels{},instruments{},samples{};double duration{};};class Analyzer{public:static std::optional<Analysis> inspect(const std::filesystem::path&p);static bool writeReport(const std::filesystem::path&p,const Analysis&a);};}
