package com.library.bean;

import java.util.ArrayList;
import java.util.List;

/**
 * 分页封装：装当前页数据、页码、每页条数、总记录数。
 * 页面上的“上一页 / 下一页 / 第 x 页”全部从这里取。
 *
 * @param <T> 列表元素类型，例如 Reader、Book
 */
public class PageBean<T> {

    private int pageNo = 1;        // 当前页码，从 1 开始
    private int pageSize = 10;     // 每页几条
    private int totalCount = 0;    // 总记录数
    private List<T> list = new ArrayList<T>();   // 当前页数据

    public PageBean() {
    }

    public PageBean(int pageNo, int pageSize) {
        this.pageNo = pageNo;
        this.pageSize = pageSize;
    }

    public int getPageNo() {
        return pageNo;
    }

    public void setPageNo(int pageNo) {
        this.pageNo = pageNo;
    }

    public int getPageSize() {
        return pageSize;
    }

    public void setPageSize(int pageSize) {
        this.pageSize = pageSize;
    }

    public int getTotalCount() {
        return totalCount;
    }

    public void setTotalCount(int totalCount) {
        this.totalCount = totalCount;
    }

    public List<T> getList() {
        return list;
    }

    public void setList(List<T> list) {
        this.list = list;
    }

    /** 总页数（至少 1 页，避免空表时显示“第 1/0 页”） */
    public int getTotalPage() {
        if (totalCount <= 0) {
            return 1;
        }
        return (totalCount + pageSize - 1) / pageSize;
    }

    /** 当前页第一条记录在结果集中的下标，供 LIMIT ?, ? 使用 */
    public int getStart() {
        return (pageNo - 1) * pageSize;
    }

    /** 上一页页码 */
    public int getPrevPage() {
        return pageNo > 1 ? pageNo - 1 : 1;
    }

    /** 下一页页码 */
    public int getNextPage() {
        return pageNo < getTotalPage() ? pageNo + 1 : getTotalPage();
    }

    /** 是否还有下一页 */
    public boolean isHasNext() {
        return pageNo < getTotalPage();
    }

    /** 是否还有上一页 */
    public boolean isHasPrev() {
        return pageNo > 1;
    }
}
