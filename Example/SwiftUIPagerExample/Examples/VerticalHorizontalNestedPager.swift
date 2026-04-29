//
//  VerticalHorizontalNestedPager.swift
//  SwiftUIPagerExample
//
//  外层上下滚动 + 内层左右滚动的嵌套 Pager 示例
//  适用于 iOS 26+ 的手势冲突解决方案
//

import SwiftUI

/// 外层垂直、内层水平的嵌套 Pager 示例
struct VerticalHorizontalNestedPager: View {
    
    // 外层垂直 Pager 的状态
    @StateObject var verticalPage: Page = .first()
    @State var verticalPageOffset: Double = 0
    
    // 内层水平 Pager 的状态（每个垂直页面一个）
    @State var horizontalPages: [Page] = [
        .first(), .first(), .first(), .first()
    ]
    
    // 数据源
    let verticalCategories = ["推荐", "热门", "最新", "精选"]
    let horizontalItems = Array(0..<6)
    
    var body: some View {
        NavigationView {
            // ========== 外层：垂直 Pager（上下滚动） ==========
            Pager(page: verticalPage,
                  data: Array(verticalCategories.indices),
                  id: \.self) { index in
                // 每个垂直页面包含一个内层水平 Pager
                verticalContentView(for: index)
            }
            .vertical()                          // 垂直方向
            .pagingPriority(.simultaneous)       // ⭐ 关键：允许手势同时识别
            .delaysTouches(false)                // ⭐ 关键：不延迟触摸识别
            .swipeInteractionArea(.allAvailable)
            .bounces(false)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("嵌套 Pager 示例")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - 垂直页面内容
    
    func verticalContentView(for index: Int) -> some View {
        let categoryName = verticalCategories[index]
        
        return VStack(spacing: 0) {
            // 分类标题
            HStack {
                Text(categoryName)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                // 页面指示器
                Text("\(index + 1)/\(verticalCategories.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color(.systemBackground))
            
            // ========== 内层：水平 Pager（左右滚动） ==========
            Pager(page: horizontalPages[index],
                  data: horizontalItems,
                  id: \.self) { itemIndex in
                horizontalItemView(itemIndex, categoryIndex: index)
            }
            .horizontal()                        // 水平方向
            .pagingPriority(.simultaneous)       // ⭐ 关键：允许手势同时识别
            .delaysTouches(false)                // ⭐ 关键：不延迟触摸识别
            .bounces(false)
            .itemSpacing(15)
            .itemAspectRatio(1.5)                // 宽高比
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            .padding(.horizontal, 16)
            
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - 水平卡片视图
    
    func horizontalItemView(_ index: Int, categoryIndex: Int) -> some View {
        let colors: [Color] = [.blue, .purple, .green, .orange, .pink, .red]
        let color = colors[index % colors.count]
        
        return VStack {
            // 卡片顶部图片区域
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.3))
                .frame(height: 120)
                .overlay(
                    Image(systemName: getIconForIndex(index))
                        .font(.system(size: 50))
                        .foregroundColor(color)
                )
            
            // 卡片内容
            VStack(alignment: .leading, spacing: 8) {
                Text("卡片 \(index + 1)")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("这是\(verticalCategories[categoryIndex])分类的内容")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.red)
                    
                    Text("\(Int.random(in: 100...999))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("详情")
                        .font(.caption)
                        .foregroundColor(color)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Helper
    
    func getIconForIndex(_ index: Int) -> String {
        let icons = ["star.fill", "flame.fill", "bolt.fill", "heart.fill", "sparkles", "crown.fill"]
        return icons[index % icons.count]
    }
}

// MARK: - 简单版本示例

/// 简化版的嵌套 Pager 示例（适合快速理解）
struct SimpleNestedPager: View {
    
    @StateObject var verticalPage: Page = .first()
    @State var horizontalPages: [Page] = [.first(), .first(), .first()]
    
    var body: some View {
        // 外层：垂直滚动
        Pager(page: verticalPage,
              data: 0..<3,
              id: \.self) { index in
            innerContentView(for: index)
        }
        .vertical()
        .pagingPriority(.simultaneous)       // ⭐ 必须
        .background(Color.gray.opacity(0.1))
    }
    
    func innerContentView(for index: Int) -> some View {
        VStack {
            Text("垂直页面 \(index + 1)")
                .font(.title2)
                .fontWeight(.bold)
                .padding()
            
            // 内层：水平滚动
            Pager(page: horizontalPages[index],
                  data: 0..<5,
                  id: \.self) { pageIndex in
                Text("水平 \(pageIndex + 1)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(12)
            }
            .horizontal()
            .pagingPriority(.simultaneous)   // ⭐ 必须
            .delaysTouches(false)            // ⭐ 必须
            .bounces(false)
            .itemSpacing(10)
            .padding(.horizontal, 20)
            .frame(height: 200)
            
            Spacer()
        }
        .background(Color.white)
        .cornerRadius(16)
        .padding()
    }
}

// MARK: - Preview

#Preview {
    VerticalHorizontalNestedPager()
}

#Preview("Simple") {
    SimpleNestedPager()
}
