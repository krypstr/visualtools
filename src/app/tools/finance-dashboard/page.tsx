"use client";

import React, { useState, useEffect } from "react";
import { format } from "date-fns";
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip as RechartsTooltip, ResponsiveContainer, PieChart, Pie, Cell } from "recharts";
import { Plus, Upload, Trash2, ArrowUpRight, ArrowDownRight, CreditCard, PiggyBank, Target, HelpCircle } from "lucide-react";

// Types
type TransactionType = "income" | "expense";
type Category = "Housing" | "Food" | "Transportation" | "Utilities" | "Entertainment" | "Shopping" | "Health" | "Salary" | "Investments" | "Other";

interface Transaction {
  id: string;
  type: TransactionType;
  amount: number;
  category: Category;
  date: string; // ISO string
  description: string;
}

// Initial Mock Data
const INITIAL_TRANSACTIONS: Transaction[] = [
  { id: "1", type: "income", amount: 5000, category: "Salary", date: "2023-10-01", description: "October Salary" },
  { id: "2", type: "expense", amount: 1500, category: "Housing", date: "2023-10-02", description: "Rent" },
  { id: "3", type: "expense", amount: 300, category: "Food", date: "2023-10-05", description: "Groceries" },
  { id: "4", type: "expense", amount: 50, category: "Transportation", date: "2023-10-06", description: "Gas" },
  { id: "5", type: "expense", amount: 120, category: "Utilities", date: "2023-10-10", description: "Electric Bill" },
  { id: "6", type: "income", amount: 500, category: "Investments", date: "2023-10-15", description: "Dividend" },
  { id: "7", type: "expense", amount: 200, category: "Entertainment", date: "2023-10-20", description: "Concert Tickets" },
  { id: "8", type: "expense", amount: 150, category: "Shopping", date: "2023-10-22", description: "New Shoes" },
];

const CATEGORIES: Category[] = ["Housing", "Food", "Transportation", "Utilities", "Entertainment", "Shopping", "Health", "Salary", "Investments", "Other"];
const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884d8', '#82ca9d', '#ffc658', '#8dd1e1', '#a4de6c', '#d0ed57'];

export default function FinanceDashboard() {
  const [transactions, setTransactions] = useState<Transaction[]>(INITIAL_TRANSACTIONS);
  const [isClient, setIsClient] = useState(false);

  // Form State
  const [newType, setNewType] = useState<TransactionType>("expense");
  const [newAmount, setNewAmount] = useState<string>("");
  const [newCategory, setNewCategory] = useState<Category>("Food");
  const [newDate, setNewDate] = useState<string>(format(new Date(), "yyyy-MM-dd"));
  const [newDescription, setNewDescription] = useState<string>("");

  useEffect(() => {
    setIsClient(true);
    // Load from local storage if available
    const saved = localStorage.getItem("finance-transactions");
    if (saved) {
      try {
        setTransactions(JSON.parse(saved));
      } catch (e) {
        console.error("Failed to parse transactions", e);
      }
    }
  }, []);

  useEffect(() => {
    if (isClient) {
      localStorage.setItem("finance-transactions", JSON.stringify(transactions));
    }
  }, [transactions, isClient]);

  const handleAddTransaction = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newAmount || isNaN(Number(newAmount))) return;

    const transaction: Transaction = {
      id: Math.random().toString(36).substring(7),
      type: newType,
      amount: Number(newAmount),
      category: newCategory,
      date: newDate,
      description: newDescription || "No description",
    };

    setTransactions([transaction, ...transactions].sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime()));

    // Reset form
    setNewAmount("");
    setNewDescription("");
  };

  const handleDeleteTransaction = (id: string) => {
    setTransactions(transactions.filter(t => t.id !== id));
  };

  const handleFileUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      // Mock file parsing
      alert(`Mock parsed ${file.name}. Added sample transactions.`);
      const mockTransactions: Transaction[] = [
        { id: Math.random().toString(), type: "expense", amount: 45.99, category: "Food", date: format(new Date(), "yyyy-MM-dd"), description: "Restaurant (Auto-imported)" },
        { id: Math.random().toString(), type: "expense", amount: 12.50, category: "Transportation", date: format(new Date(), "yyyy-MM-dd"), description: "Uber (Auto-imported)" }
      ];
      setTransactions(prev => [...mockTransactions, ...prev].sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime()));
    }
  };

  // Calculations
  const totalIncome = transactions.filter(t => t.type === "income").reduce((sum, t) => sum + t.amount, 0);
  const totalExpense = transactions.filter(t => t.type === "expense").reduce((sum, t) => sum + t.amount, 0);
  const balance = totalIncome - totalExpense;

  // Chart Data Preparation
  const chartData = [...transactions].reverse().reduce((acc: {date: string; income: number; expense: number;}[], curr) => {
    const date = curr.date;
    const existing = acc.find(item => item.date === date);

    if (existing) {
      if (curr.type === 'income') existing.income += curr.amount;
      else existing.expense += curr.amount;
    } else {
      acc.push({
        date,
        income: curr.type === 'income' ? curr.amount : 0,
        expense: curr.type === 'expense' ? curr.amount : 0
      });
    }
    return acc;
  }, []).sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime());

  // Expenses by Category Data
  const expensesByCategory = transactions
    .filter(t => t.type === 'expense')
    .reduce((acc: Record<string, number>, curr) => {
      acc[curr.category] = (acc[curr.category] || 0) + curr.amount;
      return acc;
    }, {});

  const pieData = Object.keys(expensesByCategory).map(key => ({
    name: key,
    value: expensesByCategory[key]
  })).sort((a, b) => b.value - a.value);

  // Financial Advice Generation
  const generateAdvice = () => {
    const advice = [];

    if (balance < 0) {
      advice.push({ type: 'warning', text: "Your spending exceeds your income. Consider reviewing your top expense categories." });
    } else if (balance > totalIncome * 0.2) {
      advice.push({ type: 'success', text: "Great job! You're saving more than 20% of your income. Consider investing the surplus." });
    }

    if (pieData.length > 0) {
      const topExpense = pieData[0];
      if (topExpense.value > totalIncome * 0.3) {
        advice.push({ type: 'warning', text: `You are spending heavily on ${topExpense.name} (${((topExpense.value/totalIncome)*100).toFixed(1)}% of income). Try to find ways to reduce this.` });
      }
    }

    // Specific category advice
    if (expensesByCategory['Food'] > totalIncome * 0.15) {
      advice.push({ type: 'info', text: "Food expenses are high. Consider meal prepping or using a grocery rewards credit card like Amex Gold for 4x points." });
    }
    if (expensesByCategory['Transportation'] > 200) {
      advice.push({ type: 'info', text: "High transportation costs. Look into public transit passes or a cashback card for gas (e.g., Citi Custom Cash)." });
    }
    if (expensesByCategory['Shopping'] > 100) {
        advice.push({ type: 'info', text: "Make sure you are using a flat 2% cashback card for general shopping to maximize returns." })
    }

    if (advice.length === 0) {
        advice.push({ type: 'success', text: "Your finances look well-balanced! Keep up the good habits."})
    }

    return advice;
  };

  const adviceList = generateAdvice();

  if (!isClient) return null;

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-4 md:p-8">
      <div className="max-w-7xl mx-auto space-y-6">

        {/* Header */}
        <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
          <div>
            <h1 className="text-3xl font-bold text-gray-900 dark:text-white flex items-center gap-2">
              <Target className="h-8 w-8 text-emerald-500" />
              Finance Dashboard
            </h1>
            <p className="text-gray-500 dark:text-gray-400">Track, analyze, and optimize your finances</p>
          </div>

          <div className="flex items-center gap-3">
             <label className="flex items-center gap-2 px-4 py-2 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg cursor-pointer hover:bg-gray-50 dark:hover:bg-gray-750 transition-colors shadow-sm">
                <Upload className="h-4 w-4 text-blue-500" />
                <span className="text-sm font-medium text-gray-700 dark:text-gray-300">Import Statement</span>
                <input type="file" className="hidden" accept=".csv,.pdf" onChange={handleFileUpload} />
             </label>
          </div>
        </div>

        {/* Overview Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">Total Balance</h3>
              <div className="p-2 bg-blue-100 dark:bg-blue-900/30 rounded-lg">
                <PiggyBank className="h-5 w-5 text-blue-600 dark:text-blue-400" />
              </div>
            </div>
            <p className={`text-3xl font-bold ${balance >= 0 ? 'text-gray-900 dark:text-white' : 'text-red-600 dark:text-red-400'}`}>
              ${balance.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
            </p>
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">Total Income</h3>
              <div className="p-2 bg-emerald-100 dark:bg-emerald-900/30 rounded-lg">
                <ArrowUpRight className="h-5 w-5 text-emerald-600 dark:text-emerald-400" />
              </div>
            </div>
            <p className="text-3xl font-bold text-emerald-600 dark:text-emerald-400">
              ${totalIncome.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
            </p>
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">Total Expenses</h3>
              <div className="p-2 bg-red-100 dark:bg-red-900/30 rounded-lg">
                <ArrowDownRight className="h-5 w-5 text-red-600 dark:text-red-400" />
              </div>
            </div>
            <p className="text-3xl font-bold text-red-600 dark:text-red-400">
              ${totalExpense.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
            </p>
          </div>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Main Chart Area */}
          <div className="lg:col-span-2 space-y-6">
            <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
              <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-6">Cash Flow</h3>
              <div className="h-[300px] w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={chartData} margin={{ top: 5, right: 20, bottom: 5, left: 0 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#374151" opacity={0.1} />
                    <XAxis dataKey="date" stroke="#6B7280" fontSize={12} tickFormatter={(str) => format(new Date(str), 'MMM d')} />
                    <YAxis stroke="#6B7280" fontSize={12} tickFormatter={(val) => `$${val}`} />
                    <RechartsTooltip
                        contentStyle={{ backgroundColor: '#1F2937', borderColor: '#374151', color: '#F3F4F6' }}
                        labelFormatter={(label) => format(new Date(label), 'MMM d, yyyy')}
                        formatter={(value: any) => [`${Number(value).toFixed(2)}`, undefined]}
                    />
                    <Line type="monotone" dataKey="income" stroke="#10B981" strokeWidth={2} dot={{ r: 4 }} activeDot={{ r: 6 }} name="Income" />
                    <Line type="monotone" dataKey="expense" stroke="#EF4444" strokeWidth={2} dot={{ r: 4 }} activeDot={{ r: 6 }} name="Expense" />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* AI Assistant / Advice Panel */}
            <div className="bg-gradient-to-br from-indigo-50 to-blue-50 dark:from-indigo-950/30 dark:to-blue-900/30 rounded-xl p-6 shadow-sm border border-indigo-100 dark:border-indigo-800">
                <div className="flex items-center gap-2 mb-4">
                    <HelpCircle className="h-6 w-6 text-indigo-600 dark:text-indigo-400" />
                    <h3 className="text-lg font-semibold text-indigo-900 dark:text-indigo-100">Financial Insights</h3>
                </div>
                <div className="space-y-3">
                    {adviceList.map((advice, i) => (
                        <div key={i} className={`p-4 rounded-lg flex items-start gap-3
                            ${advice.type === 'warning' ? 'bg-red-100/50 dark:bg-red-900/20 text-red-800 dark:text-red-200 border border-red-200 dark:border-red-800/50' :
                              advice.type === 'success' ? 'bg-emerald-100/50 dark:bg-emerald-900/20 text-emerald-800 dark:text-emerald-200 border border-emerald-200 dark:border-emerald-800/50' :
                              'bg-blue-100/50 dark:bg-blue-900/20 text-blue-800 dark:text-blue-200 border border-blue-200 dark:border-blue-800/50'}`}>
                            {advice.type === 'warning' && <ArrowDownRight className="h-5 w-5 shrink-0 mt-0.5" />}
                            {advice.type === 'success' && <ArrowUpRight className="h-5 w-5 shrink-0 mt-0.5" />}
                            {advice.type === 'info' && <CreditCard className="h-5 w-5 shrink-0 mt-0.5" />}
                            <p className="text-sm">{advice.text}</p>
                        </div>
                    ))}
                </div>
            </div>
          </div>

          {/* Right Sidebar */}
          <div className="space-y-6">
            {/* Add Transaction Form */}
            <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
              <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">Add Transaction</h3>
              <form onSubmit={handleAddTransaction} className="space-y-4">
                <div className="flex rounded-md shadow-sm">
                  <button
                    type="button"
                    onClick={() => setNewType("expense")}
                    className={`flex-1 px-4 py-2 text-sm font-medium rounded-l-lg border ${
                      newType === "expense"
                        ? "bg-red-50 text-red-700 border-red-200 dark:bg-red-900/30 dark:text-red-400 dark:border-red-800"
                        : "bg-white text-gray-700 border-gray-300 dark:bg-gray-800 dark:text-gray-300 dark:border-gray-600 hover:bg-gray-50 dark:hover:bg-gray-700"
                    }`}
                  >
                    Expense
                  </button>
                  <button
                    type="button"
                    onClick={() => setNewType("income")}
                    className={`flex-1 px-4 py-2 text-sm font-medium rounded-r-lg border-t border-b border-r ${
                      newType === "income"
                        ? "bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-900/30 dark:text-emerald-400 dark:border-emerald-800"
                        : "bg-white text-gray-700 border-gray-300 dark:bg-gray-800 dark:text-gray-300 dark:border-gray-600 hover:bg-gray-50 dark:hover:bg-gray-700"
                    }`}
                  >
                    Income
                  </button>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Amount</label>
                  <div className="relative">
                    <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                      <span className="text-gray-500 sm:text-sm">$</span>
                    </div>
                    <input
                      type="number"
                      step="0.01"
                      required
                      value={newAmount}
                      onChange={(e) => setNewAmount(e.target.value)}
                      className="pl-7 block w-full rounded-lg border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm px-3 py-2 border outline-none"
                      placeholder="0.00"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Category</label>
                  <select
                    value={newCategory}
                    onChange={(e) => setNewCategory(e.target.value as Category)}
                    className="block w-full rounded-lg border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm px-3 py-2 border outline-none"
                  >
                    {CATEGORIES.map(c => <option key={c} value={c}>{c}</option>)}
                  </select>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Date</label>
                  <input
                    type="date"
                    required
                    value={newDate}
                    onChange={(e) => setNewDate(e.target.value)}
                    className="block w-full rounded-lg border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm px-3 py-2 border outline-none"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Description</label>
                  <input
                    type="text"
                    value={newDescription}
                    onChange={(e) => setNewDescription(e.target.value)}
                    className="block w-full rounded-lg border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white shadow-sm focus:border-blue-500 focus:ring-blue-500 sm:text-sm px-3 py-2 border outline-none"
                    placeholder="E.g., Groceries at Whole Foods"
                  />
                </div>

                <button
                  type="submit"
                  className="w-full flex justify-center py-2 px-4 border border-transparent rounded-lg shadow-sm text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 transition-colors"
                >
                  <Plus className="h-5 w-5 mr-1" />
                  Add Transaction
                </button>
              </form>
            </div>

            {/* Expenses Breakdown */}
            {pieData.length > 0 && (
                <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
                <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">Expenses by Category</h3>
                <div className="h-[200px] w-full">
                    <ResponsiveContainer width="100%" height="100%">
                    <PieChart>
                        <Pie
                        data={pieData}
                        cx="50%"
                        cy="50%"
                        innerRadius={60}
                        outerRadius={80}
                        paddingAngle={5}
                        dataKey="value"
                        >
                        {pieData.map((entry, index) => (
                            <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                        ))}
                        </Pie>
                        <RechartsTooltip
                            formatter={(value: any) => [`${Number(value).toFixed(2)}`, undefined]}
                            contentStyle={{ backgroundColor: '#1F2937', borderColor: '#374151', color: '#F3F4F6', borderRadius: '0.5rem' }}
                        />
                    </PieChart>
                    </ResponsiveContainer>
                </div>
                <div className="mt-4 space-y-2 max-h-40 overflow-y-auto pr-2 custom-scrollbar">
                    {pieData.map((entry, index) => (
                        <div key={entry.name} className="flex items-center justify-between text-sm">
                            <div className="flex items-center gap-2">
                                <div className="w-3 h-3 rounded-full" style={{ backgroundColor: COLORS[index % COLORS.length] }}></div>
                                <span className="text-gray-600 dark:text-gray-300">{entry.name}</span>
                            </div>
                            <span className="font-medium text-gray-900 dark:text-white">${entry.value.toFixed(2)}</span>
                        </div>
                    ))}
                </div>
                </div>
            )}
          </div>
        </div>

        {/* Recent Transactions List */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">Recent Transactions</h3>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm text-gray-500 dark:text-gray-400">
              <thead className="text-xs text-gray-700 uppercase bg-gray-50 dark:bg-gray-700/50 dark:text-gray-400">
                <tr>
                  <th scope="col" className="px-6 py-3 rounded-l-lg">Date</th>
                  <th scope="col" className="px-6 py-3">Description</th>
                  <th scope="col" className="px-6 py-3">Category</th>
                  <th scope="col" className="px-6 py-3">Amount</th>
                  <th scope="col" className="px-6 py-3 rounded-r-lg text-right">Actions</th>
                </tr>
              </thead>
              <tbody>
                {transactions.slice(0, 10).map((t) => (
                  <tr key={t.id} className="bg-white dark:bg-gray-800 border-b dark:border-gray-700 last:border-0 hover:bg-gray-50 dark:hover:bg-gray-750 transition-colors">
                    <td className="px-6 py-4 whitespace-nowrap">{format(new Date(t.date), 'MMM d, yyyy')}</td>
                    <td className="px-6 py-4 font-medium text-gray-900 dark:text-white">{t.description}</td>
                    <td className="px-6 py-4">
                        <span className="px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300">
                            {t.category}
                        </span>
                    </td>
                    <td className={`px-6 py-4 font-semibold ${t.type === 'income' ? 'text-emerald-600 dark:text-emerald-400' : 'text-gray-900 dark:text-white'}`}>
                      {t.type === 'income' ? '+' : '-'}${t.amount.toFixed(2)}
                    </td>
                    <td className="px-6 py-4 text-right">
                      <button
                        onClick={() => handleDeleteTransaction(t.id)}
                        className="text-red-500 hover:text-red-700 dark:text-red-400 dark:hover:text-red-300 p-1 rounded-md hover:bg-red-50 dark:hover:bg-red-900/30 transition-colors"
                        title="Delete Transaction"
                      >
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </td>
                  </tr>
                ))}
                {transactions.length === 0 && (
                    <tr>
                        <td colSpan={5} className="px-6 py-8 text-center text-gray-500 dark:text-gray-400">
                            No transactions found. Add one to get started!
                        </td>
                    </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>

      </div>
    </div>
  );
}
