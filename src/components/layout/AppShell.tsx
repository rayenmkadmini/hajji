import React from 'react';

interface AppShellProps {
  children: React.ReactNode;
}

export const AppShell: React.FC<AppShellProps> = ({ children }) => {
  return (
    <div className="min-h-screen flex flex-col">
      <header className="h-16 bg-white border-b border-gray-200 fixed top-0 w-full z-10">
        {/* Header content */}
      </header>
      <div className="flex flex-1 pt-16">
        <aside className="w-64 bg-gray-50 border-r border-gray-200 hidden md:block">
          {/* Sidebar content */}
        </aside>
        <main className="flex-1 p-6 bg-gray-50">
          {children}
        </main>
      </div>
    </div>
  );
};
