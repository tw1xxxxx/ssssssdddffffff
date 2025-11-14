import React, { useState, useEffect, useRef } from 'react';
import { useReservation } from '../App';
import { loadPhotos } from '../utils/fileStorage';
import './Home.css';

const Home = () => {
  const [scrollY, setScrollY] = useState(0);
  const heroRef = useRef(null);
  const { openReservationModal } = useReservation();
  const [photos, setPhotos] = useState([]);

  useEffect(() => {
    const handleScroll = () => {
      if (heroRef.current) {
        const rect = heroRef.current.getBoundingClientRect();
        const heroHeight = heroRef.current.offsetHeight;
        
        // Вычисляем прогресс скролла относительно hero секции
        // Когда секция полностью видна сверху, прогресс = 0
        // Когда секция полностью прокручена, прогресс = 1
        let scrollProgress = 0;
        
        if (rect.top < 0 && rect.bottom > 0) {
          // Секция частично или полностью прокручена
          scrollProgress = Math.min(Math.abs(rect.top) / heroHeight, 1);
        } else if (rect.top >= 0) {
          // Секция еще не начала прокручиваться
          scrollProgress = 0;
        } else {
          // Секция полностью прокручена
          scrollProgress = 1;
        }
        
        setScrollY(scrollProgress);
      }
    };

    window.addEventListener('scroll', handleScroll, { passive: true });
    handleScroll(); // Вызываем сразу для начальной позиции

    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  useEffect(() => {
    const loadPhotosFromFile = async () => {
      try {
        console.log('📸 Home: Загрузка фотографий...');
        const loadedPhotos = await loadPhotos();
        console.log('📸 Home: Загружено фотографий:', loadedPhotos.length);
        
        if (Array.isArray(loadedPhotos) && loadedPhotos.length > 0) {
          // Проверяем, что все фотографии валидны
          const validPhotos = loadedPhotos.filter(photo => {
            const isValid = photo && 
                           photo.id && 
                           photo.image && 
                           photo.image.trim() && 
                           photo.image.startsWith('data:image');
            if (!isValid) {
              console.warn('📸 Home: Пропущена невалидная фотография:', photo);
            }
            return isValid;
          });
          
          console.log('📸 Home: Валидных фотографий:', validPhotos.length);
          setPhotos(validPhotos);
        } else {
          console.log('📸 Home: Фотографии не найдены');
          setPhotos([]);
        }
      } catch (error) {
        console.error('❌ Home: Ошибка загрузки фотографий:', error);
        setPhotos([]);
      }
    };

    loadPhotosFromFile();
    
    // Обновляем фотографии каждые 5 секунд, чтобы подхватывать новые
    const interval = setInterval(loadPhotosFromFile, 5000);
    
    // Также обновляем при фокусе на вкладке
    const handleFocus = () => {
      loadPhotosFromFile();
    };
    window.addEventListener('focus', handleFocus);
    
    return () => {
      clearInterval(interval);
      window.removeEventListener('focus', handleFocus);
    };
  }, []);

  // Вычисляем стили для эффекта параллакса
  const backgroundScale = 1 + scrollY * 0.1; // Увеличиваем масштаб при скролле (более тонкий эффект)
  const backgroundY = scrollY * 50; // Смещение фона
  const overlayOpacity = 0.5 + scrollY * 0.3; // Увеличиваем затемнение при скролле

  return (
    <div className="home">
      {/* Hero Section */}
      <section 
        ref={heroRef}
        className="hero"
      >
        <div 
          className="hero-background"
          style={{
            backgroundImage: `url(${process.env.PUBLIC_URL}/background.png)`,
            transform: `scale(${backgroundScale}) translateY(${backgroundY}px)`,
          }}
        />
        <div 
          className="hero-overlay"
          style={{
            opacity: overlayOpacity
          }}
        />
        <div className="hero-content">
          <div className="glass-container">
            <h1 
              className="hero-title"
              style={{
                transform: `translateY(${scrollY * 30}px)`,
                opacity: 1 - scrollY * 0.8
              }}
            >
              Добро пожаловать в "Тбилиси"
            </h1>
            <p 
              className="hero-subtitle"
              style={{
                transform: `translateY(${scrollY * 20}px)`,
                opacity: 1 - scrollY * 0.8
              }}
            >
              Место, где встречаются вкус и уют
            </p>
            <button 
              className="cta-button"
              onClick={openReservationModal}
              style={{
                transform: `translateY(${scrollY * 15}px)`,
                opacity: 1 - scrollY * 0.8
              }}
            >
              Забронировать стол
            </button>
          </div>
        </div>
      </section>

      {/* About Section */}
      <section className="about">
        <div className="container">
          <h2>О нашем ресторане</h2>
          <div className="about-content">
            <p>
              Ресторан «Тбилиси» — это место, где вы можете насладиться аутентичной грузинской кухней и домашней атмосферой. Гости отмечают, что интерьер ресторана выполнен в грузинском стиле, с оружием на стенах и настоящим камином.
            </p>
            <p>
              Наша команда шеф-поваров тщательно отбирает ингредиенты и создает 
              меню, которое удовлетворит даже самого искушенного гурмана. 
              У нас вы найдете идеальное сочетание вкуса, качества и атмосферы.
              Кроме того, в ресторане играет живая музыка, что делает его идеальным местом для отдыха с друзьями или семьей
            </p>
          </div>
        </div>
      </section>

      {/* Gallery Section */}
      <section className="gallery">
        <div className="container">
          <h2>Наша галерея</h2>
          {photos.length > 0 ? (
            <div className="gallery-grid">
              {photos.map(photo => {
                // Проверяем, что фотография валидна
                if (!photo || !photo.id || !photo.image || !photo.image.startsWith('data:image')) {
                  console.warn('📸 Home: Пропущена невалидная фотография:', photo);
                  return null;
                }
                
                return (
                  <div key={photo.id} className="gallery-item">
                    <img 
                      src={photo.image}
                      alt={photo.caption || 'Фото ресторана Тбилиси'}
                      className="gallery-image"
                      loading="lazy"
                      onError={(e) => {
                        console.error('❌ Home: Ошибка загрузки изображения для фото ID:', photo.id);
                        e.target.src = 'https://via.placeholder.com/300x200/8B7355/FFFFFF?text=Тбилиси';
                      }}
                      onLoad={() => {
                        console.log('✅ Home: Изображение загружено для фото ID:', photo.id);
                      }}
                    />
                    {photo.caption && photo.caption.trim() && (
                      <div className="gallery-caption">{photo.caption}</div>
                    )}
                  </div>
                );
              })}
            </div>
          ) : (
            <p className="no-photos">Фотографии скоро появятся</p>
          )}
        </div>
      </section>
    </div>
  );
};

export default Home;