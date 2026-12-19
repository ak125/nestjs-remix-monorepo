/**
 * ContentTabs — Tabs populaires / récents / catégories
 */
import {
  TrendingUp,
  Clock,
  Eye,
  ArrowRight,
  Hash,
  Calendar,
  BookOpen,
  ChevronRight,
} from "lucide-react";
import { Link } from "react-router";
import { Badge } from "~/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "~/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "~/components/ui/tabs";
import { ArticleBadges } from "./ArticleBadges";
import {
  type BlogArticle,
  getArticleUrl,
  formatReadingTime,
  formatViews,
  formatDate,
  getTypeLabel,
} from "./blog-helpers";
import { CATEGORY_CARDS } from "./CategoriesSection";

interface ContentTabsProps {
  filteredArticles: BlogArticle[];
  recentArticles: BlogArticle[];
}

export function ContentTabs({
  filteredArticles,
  recentArticles,
}: ContentTabsProps) {
  return (
    <section className="py-20 bg-gradient-to-br from-gray-50 to-slate-50">
      <div className="container mx-auto px-4">
        <Tabs defaultValue="popular" className="w-full">
          <div className="flex flex-col md:flex-row justify-between items-start md:items-center mb-12 gap-4">
            <div>
              <h2 className="text-4xl font-bold text-gray-900 mb-4">
                Découvrez nos contenus
              </h2>
              <p className="text-xl text-gray-600">
                Articles, guides et conseils pour tous les niveaux
              </p>
            </div>

            <div className="flex items-center gap-3 w-full md:w-auto">
              <TabsList className="grid h-auto grid-cols-3 w-full md:w-auto [&_button]:px-1 [&_button]:text-xs sm:[&_button]:text-sm [&_svg]:hidden sm:[&_svg]:block">
                <TabsTrigger
                  value="popular"
                  className="flex items-center gap-2"
                >
                  <TrendingUp className="w-4 h-4" />
                  Populaires
                </TabsTrigger>
                <TabsTrigger value="recent" className="flex items-center gap-2">
                  <Clock className="w-4 h-4" />
                  Récents
                </TabsTrigger>
                <TabsTrigger
                  value="categories"
                  className="flex items-center gap-2"
                >
                  <Hash className="w-4 h-4" />
                  Catégories
                </TabsTrigger>
              </TabsList>
              <Link
                to="/reference-auto"
                className="hidden md:inline-flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium text-foreground bg-muted hover:bg-muted transition-colors"
              >
                <BookOpen className="w-4 h-4" />
                Glossaire
              </Link>
            </div>
          </div>

          {/* Articles populaires */}
          <TabsContent value="popular" className="mt-8">
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
              {filteredArticles.map((article) => (
                <div
                  key={article.id}
                  className="hover:-translate-y-1 transition-transform duration-300"
                >
                  <Card className="group h-full hover:shadow-xl transition-all duration-300 border-0 bg-white/80 backdrop-blur-xs overflow-hidden">
                    {article.featuredImage && (
                      <div className="h-48 relative overflow-hidden">
                        <img
                          src={article.featuredImage}
                          alt={article.title}
                          width={400}
                          height={192}
                          loading="lazy"
                          decoding="async"
                          className="w-full h-full object-contain p-2 group-hover:scale-105 transition-transform duration-300"
                        />
                        {article.isPopular && (
                          <div className="absolute top-3 right-3">
                            <Badge className="bg-gradient-to-r from-pink-500 to-red-500 text-white">
                              <TrendingUp className="w-3 h-3 mr-1" />
                              Populaire
                            </Badge>
                          </div>
                        )}
                      </div>
                    )}

                    <CardHeader className="pb-3">
                      <div className="flex items-center justify-between mb-3">
                        <Badge
                          variant="secondary"
                          className="bg-info/20 text-info"
                        >
                          {getTypeLabel(article.type)}
                        </Badge>
                        <div className="flex items-center text-sm text-gray-500">
                          <Eye className="w-4 h-4 mr-1" />
                          {formatViews(article.viewsCount)} vues
                        </div>
                      </div>
                      <ArticleBadges badges={article.badges} maxBadges={2} />
                      <CardTitle className="text-xl group-hover:text-blue-600 transition-colors leading-tight mt-1">
                        <Link to={getArticleUrl(article)}>{article.title}</Link>
                      </CardTitle>
                    </CardHeader>

                    <CardContent>
                      <p className="text-gray-600 mb-4 line-clamp-3 leading-relaxed">
                        {article.excerpt}
                      </p>

                      <div className="flex items-center justify-between text-sm text-gray-500 mb-4">
                        <div className="flex items-center">
                          <Clock className="w-4 h-4 mr-1" />
                          {formatReadingTime(article.readingTime)}
                        </div>
                        <div className="flex items-center">
                          <Calendar className="w-4 h-4 mr-1" />
                          {formatDate(article)}
                        </div>
                      </div>

                      <div className="flex items-center gap-3">
                        <Link
                          prefetch="intent"
                          to={getArticleUrl(article)}
                          className="text-blue-600 hover:text-blue-800 font-medium group-hover:underline inline-flex items-center"
                        >
                          Lire la suite
                          <ArrowRight className="w-4 h-4 ml-1 group-hover:translate-x-1 transition-transform" />
                        </Link>
                        {article.pg_alias && (
                          <Link
                            to={`/pieces/${article.pg_alias}`}
                            className="text-xs text-gray-500 hover:text-blue-600 transition-colors"
                          >
                            Voir les pièces →
                          </Link>
                        )}
                      </div>
                    </CardContent>
                  </Card>
                </div>
              ))}
            </div>
          </TabsContent>

          {/* Articles récents */}
          <TabsContent value="recent" className="mt-8">
            {recentArticles && recentArticles.length > 0 ? (
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                {recentArticles.slice(0, 6).map((article) => (
                  <div
                    key={article.id}
                    className="hover:translate-x-1 transition-transform duration-200"
                  >
                    <Card className="group flex flex-row min-h-32 hover:shadow-lg transition-all duration-300 border-0 bg-white/80 backdrop-blur-xs overflow-hidden">
                      {article.featuredImage && (
                        <div className="w-20 sm:w-32 shrink-0 relative overflow-hidden">
                          <img
                            src={article.featuredImage}
                            alt={article.title}
                            className="w-full h-full object-contain p-2 group-hover:scale-105 transition-transform duration-300"
                            loading="lazy"
                          />
                        </div>
                      )}
                      <div className="min-w-0 flex-1 p-3 flex flex-col gap-2 justify-between">
                        <div>
                          <div className="flex items-center gap-2 mb-2">
                            <Badge variant="secondary" className="text-xs">
                              {getTypeLabel(article.type)}
                            </Badge>
                          </div>
                          <h3 className="text-base sm:text-lg leading-snug font-semibold group-hover:text-blue-600 transition-colors">
                            <Link to={getArticleUrl(article)}>
                              {article.title}
                            </Link>
                          </h3>
                        </div>
                        <div className="flex items-center justify-between text-xs text-gray-500">
                          <span>{formatReadingTime(article.readingTime)}</span>
                          <div className="flex items-center gap-2">
                            {article.pg_alias && (
                              <Link
                                to={`/pieces/${article.pg_alias}`}
                                className="text-gray-400 hover:text-blue-600 transition-colors"
                              >
                                Pièces →
                              </Link>
                            )}
                            <Link
                              prefetch="intent"
                              to={getArticleUrl(article)}
                              className="text-blue-600 hover:text-blue-800 font-medium"
                            >
                              Lire →
                            </Link>
                          </div>
                        </div>
                      </div>
                    </Card>
                  </div>
                ))}
              </div>
            ) : (
              <div className="text-center py-12">
                <BookOpen className="w-12 h-12 mx-auto mb-4 text-gray-400" />
                <p className="text-gray-600">Aucun article récent disponible</p>
              </div>
            )}
          </TabsContent>

          {/* Catégories */}
          <TabsContent value="categories" className="mt-8">
            <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
              {CATEGORY_CARDS.map(
                ({ title, href, icon: Icon, description }) => (
                  <Link
                    key={href}
                    to={href}
                    className="group rounded-xl focus-visible:ring-2"
                  >
                    <Card className="h-full hover:shadow-md">
                      <CardHeader>
                        <Icon className="h-6 w-6 text-blue-700" />
                        <CardTitle className="flex items-center justify-between gap-2 text-lg">
                          {title}
                          <ChevronRight className="h-5 w-5 shrink-0" />
                        </CardTitle>
                        <p className="text-sm text-gray-600">{description}</p>
                      </CardHeader>
                    </Card>
                  </Link>
                ),
              )}
            </div>
          </TabsContent>
        </Tabs>
      </div>
    </section>
  );
}
