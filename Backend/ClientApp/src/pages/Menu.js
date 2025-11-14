import React, { useState, useEffect, useRef } from 'react';
import './Menu.css';
import { defaultMenu } from '../data/defaultMenu';
import { loadMenu, loadCategories } from '../utils/fileStorage';

const Menu = () => {
  const [expandedItem, setExpandedItem] = useState(null);
  const [menuItems, setMenuItems] = useState([]);
  const [categories, setCategories] = useState([]);
  const [activeCategory, setActiveCategory] = useState(null);
  const [showCategoryBar, setShowCategoryBar] = useState(false);
  const categoryRefs = useRef({});
  const categoryBarRef = useRef(null);
  const activeButtonRef = useRef(null);

  useEffect(() => {
    const loadMenuFromFile = async () => {
      try {
        // Загружаем категории из файла
        const loadedCategories = await loadCategories();
        if (Array.isArray(loadedCategories) && loadedCategories.length > 0) {
          loadedCategories.sort((a, b) => a.order - b.order);
          setCategories(loadedCategories);
        } else {
          // Базовые категории по умолчанию
          const defaultCategories = [
            { id: 1, key: 'cold', name: 'Холодные закуски', order: 1 },
            { id: 2, key: 'salads', name: 'Салаты', order: 2 },
            { id: 3, key: 'hot', name: 'Горячие блюда', order: 3 },
            { id: 4, key: 'drinks', name: 'Напитки', order: 4 }
          ];
          setCategories(defaultCategories);
        }

        // Загружаем меню из файла
        const loadedMenu = await loadMenu();
        if (Array.isArray(loadedMenu) && loadedMenu.length > 0) {
          setMenuItems(loadedMenu);
        } else {
          // Если меню пустое, используем базовое меню
          setMenuItems([...defaultMenu]);
        }
      } catch (error) {
        console.error('Ошибка загрузки меню:', error);
        setMenuItems([...defaultMenu]);
        setCategories([
          { id: 1, key: 'cold', name: 'Холодные закуски', order: 1 },
          { id: 2, key: 'salads', name: 'Салаты', order: 2 },
          { id: 3, key: 'hot', name: 'Горячие блюда', order: 3 },
          { id: 4, key: 'drinks', name: 'Напитки', order: 4 }
        ]);
      }
    };

    loadMenuFromFile();
  }, []);

  const toggleExpand = (itemId) => {
    setExpandedItem(expandedItem === itemId ? null : itemId);
  };

  const formatPrice = (price) => {
    const priceNum = parseInt(price);
    return isNaN(priceNum) ? '0 ₽' : `${priceNum} ₽`;
  };

  const handleImageError = (e) => {
    e.target.src = 'https://via.placeholder.com/300x200/8B7355/FFFFFF?text=Тбилиси';
  };

  // Группируем блюда по категориям
  const categorizedItems = categories.map(category => ({
    category,
    items: menuItems.filter(item => item.category === category.key)
  })).filter(group => group.items.length > 0);

  // Отслеживание скролла для определения активной категории
  useEffect(() => {
    const handleScroll = () => {
      const scrollY = window.scrollY;
      const isMobile = window.innerWidth <= 768;
      
      // Показываем панель категорий после скролла вниз (только на мобильных)
      if (isMobile) {
        const shouldShow = scrollY > 200;
        setShowCategoryBar(shouldShow);
        // Скрываем Header при показе панели категорий
        const header = document.querySelector('.header');
        if (header) {
          if (shouldShow) {
            header.style.transform = 'translateY(-100%)';
          } else {
            header.style.transform = 'translateY(0)';
          }
        }
      } else {
        setShowCategoryBar(false);
        // Показываем Header на десктопе
        const header = document.querySelector('.header');
        if (header) {
          header.style.transform = 'translateY(0)';
        }
      }
      
      // Определяем активную категорию на основе позиции скролла
      let currentActive = null;
      const offset = isMobile ? 100 : 150; // Отступ для определения активной категории
      
      categorizedItems.forEach(({ category }) => {
        const element = categoryRefs.current[category.id];
        if (element) {
          const rect = element.getBoundingClientRect();
          if (rect.top <= offset && rect.bottom > offset) {
            currentActive = category.id;
          }
        }
      });
      
      // Если мы в самом верху, выбираем первую категорию
      if (scrollY < 100 && categorizedItems.length > 0) {
        currentActive = categorizedItems[0].category.id;
      }
      
      if (currentActive !== activeCategory) {
        setActiveCategory(currentActive);
        
        // Автоматический скролл кнопок в панели, чтобы активная была по центру или левее центра (только на мобильных)
        if (isMobile && activeButtonRef.current && categoryBarRef.current) {
          // Используем setTimeout для того, чтобы дать время на обновление DOM
          setTimeout(() => {
            if (activeButtonRef.current && categoryBarRef.current) {
              const scrollContainer = categoryBarRef.current.querySelector('.category-bar-scroll');
              if (scrollContainer) {
                const button = activeButtonRef.current;
                const containerRect = scrollContainer.getBoundingClientRect();
                const buttonRect = button.getBoundingClientRect();
                
                // Вычисляем позицию, чтобы кнопка была по центру или левее центра (примерно на 1/3 от центра)
                const containerCenter = containerRect.width / 2;
                const targetPosition = containerCenter - (containerRect.width / 3); // Позиция левее центра
                const buttonLeft = button.offsetLeft; // Позиция кнопки относительно контейнера
                const scrollOffset = buttonLeft - targetPosition;
                
                scrollContainer.scrollTo({
                  left: Math.max(0, scrollOffset), // Не скроллим в отрицательную сторону
                  behavior: 'smooth'
                });
              }
            }
          }, 100);
        }
      }
    };

    const handleResize = () => {
      // При изменении размера окна проверяем, нужно ли показывать панель
      const header = document.querySelector('.header');
      if (window.innerWidth > 768) {
        setShowCategoryBar(false);
        // Показываем Header на десктопе
        if (header) {
          header.style.transform = 'translateY(0)';
        }
      } else {
        handleScroll();
      }
    };

    window.addEventListener('scroll', handleScroll, { passive: true });
    window.addEventListener('resize', handleResize);
    handleScroll(); // Вызываем сразу для начального состояния
    
    return () => {
      window.removeEventListener('scroll', handleScroll);
      window.removeEventListener('resize', handleResize);
      // Восстанавливаем Header при размонтировании
      const header = document.querySelector('.header');
      if (header) {
        header.style.transform = 'translateY(0)';
      }
    };
  }, [categorizedItems, activeCategory]);

  // Функция для скролла к категории
  const scrollToCategory = (categoryId) => {
    const element = categoryRefs.current[categoryId];
    if (element) {
      const offset = 80; // Отступ сверху для панели категорий
      const elementPosition = element.getBoundingClientRect().top + window.scrollY;
      const offsetPosition = elementPosition - offset;
      
      window.scrollTo({
        top: offsetPosition,
        behavior: 'smooth'
      });
      
      setActiveCategory(categoryId);
      
      // Автоматический скролл кнопок в панели при клике (только на мобильных)
      if (window.innerWidth <= 768 && categoryBarRef.current) {
        setTimeout(() => {
          const scrollContainer = categoryBarRef.current.querySelector('.category-bar-scroll');
          // Находим кнопку по categoryId
          const button = scrollContainer?.querySelector(`[data-category-id="${categoryId}"]`);
          if (scrollContainer && button) {
            const containerRect = scrollContainer.getBoundingClientRect();
            const buttonRect = button.getBoundingClientRect();
            
            // Вычисляем позицию, чтобы кнопка была по центру или левее центра (примерно на 1/3 от центра)
            const containerCenter = containerRect.width / 2;
            const targetPosition = containerCenter - (containerRect.width / 3); // Позиция левее центра
            const buttonLeft = button.offsetLeft; // Позиция кнопки относительно контейнера
            const scrollOffset = buttonLeft - targetPosition;
            
            scrollContainer.scrollTo({
              left: Math.max(0, scrollOffset), // Не скроллим в отрицательную сторону
              behavior: 'smooth'
            });
          }
        }, 150);
      }
    }
  };

  return (
    <div className={`menu-page ${showCategoryBar ? 'category-bar-visible' : ''}`}>
      {/* Панель категорий для мобильной версии */}
      {categorizedItems.length > 0 && (
        <div className={`category-bar ${showCategoryBar ? 'visible' : ''}`} ref={categoryBarRef}>
          <div className="category-bar-scroll">
            {categorizedItems.map(({ category }) => (
              <button
                key={category.id}
                ref={activeCategory === category.id ? activeButtonRef : null}
                data-category-id={category.id}
                className={`category-bar-button ${activeCategory === category.id ? 'active' : ''}`}
                onClick={() => scrollToCategory(category.id)}
              >
                {category.name}
              </button>
            ))}
          </div>
        </div>
      )}
      
      <div className="container">
        <h1 className="menu-title">Меню ресторана "Тбилиси"</h1>
        
        {categorizedItems.map(({ category, items }) => (
          <section 
            key={category.id} 
            className="menu-category"
            ref={(el) => {
              if (el) categoryRefs.current[category.id] = el;
            }}
          >
            <h2 className="category-title">{category.name}</h2>
            <div className="menu-grid">
              {items.map(item => (
                <div key={item.id} className="menu-item">
                  <div className="item-image">
                    <img 
                      src={item.image} 
                      alt={item.name}
                      onError={handleImageError}
                    />
                  </div>
                  <div className="item-content">
                    <div className="item-header">
                      <h3 className="item-name">{item.name}</h3>
                      <div className="item-price-weight">
                        <span className="item-price">{formatPrice(item.price)}</span>
                        <span className="item-weight">· {item.weight}</span>
                      </div>
                    </div>
                    <button 
                      className="details-btn"
                      onClick={() => toggleExpand(item.id)}
                    >
                      {expandedItem === item.id ? 'Скрыть' : 'Подробнее'}
                    </button>
                    {expandedItem === item.id && (
                      <div className="item-description">
                        {item.description}
                      </div>
                    )}
                  </div>
                </div>
              ))}
            </div>
          </section>
        ))}
        
        {categorizedItems.length === 0 && (
          <div className="empty-menu-message">
            <h2>Меню временно недоступно</h2>
            <p>Пожалуйста, зайдите позже или свяжитесь с администратором</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default Menu;